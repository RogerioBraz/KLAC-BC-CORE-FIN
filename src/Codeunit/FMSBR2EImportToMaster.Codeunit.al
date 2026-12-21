codeunit 62211 "FMSBR 2E Import to Master"
{
    // FA Ledger Entry e tabela PROTEGIDA: mesmo com SUPER, o usuario so tem
    // permissao indireta. Escrever nela exige a propriedade Permissions
    // declarando o acesso neste objeto. Sem isso todo Modify falha com
    // 'permissions prevented the action' (era o que dava 10.150 erros).
    Permissions = tabledata "FA Ledger Entry" = m;
    // Converte as linhas do staging (FMSBR 2E Import Buffer) nos registros
    // definitivos: um FMSBR Contract por 2E Contract Code e um FMSBR Vehicle
    // por veiculo (placa/chassi). A chave de deduplicacao da planilha e
    // Codigo + Item + Placa; quando a mesma chave vem repetida, vale a linha
    // com a maior Data de Cadastro.

    /// Resultado do processamento de um lote (devolvido em texto e no
    /// contador de linhas marcadas, para o usuario ver o que aconteceu).
    procedure ProcessImport(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        ProcessedCount: Integer;
        DuplicateCount: Integer;
        ErrorCount: Integer;
    begin
        CheckConfiguration();

        Buffer.SetRange("Import No.", ImportNo);
        if Buffer.IsEmpty then
            Error(NoLinesErr, ImportNo);

        // Sem SetLoadFields aqui: este laco grava (Modify) e passa a linha
        // para as rotinas de escrita, que precisam de TODOS os campos do 2E.
        // Partial records em laco de escrita arrisca JIT load e leitura
        // inconsistente; 26 mil linhas nao justificam a micro-otimizacao.
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if not Buffer.Processed then begin
                // Linha superada por outra mais recente da mesma chave.
                if not IsLatestLineForKey(Buffer, TempLine) then begin
                    Buffer.Status := Buffer.Status::Invalid;
                    Buffer.Processed := true;
                    Buffer."Error Message" := CopyStr(DuplicateKeyErr, 1, 250);
                    Buffer.Modify();
                    DuplicateCount += 1;
                end
                else begin
                    // Toda a escrita acontece na procedure chamada, nunca
                    // dentro de um TryFunction.
                    if ProcessLine(Buffer) then begin
                        ProcessedCount += 1;
                        Buffer.Status := Buffer.Status::Processed;
                        Buffer.Processed := true;
                        Buffer."Error Message" := '';
                    end
                    else begin
                        ErrorCount += 1;
                        Buffer.Status := Buffer.Status::Invalid;
                        Buffer.Processed := false;
                        Buffer."Error Message" := CopyStr(LastErrorText(), 1, 250);
                    end;
                    Buffer.Modify();
                end;
            end;
        until Buffer.Next() = 0;

        LastResultText := StrSubstNo(ResultTxt, ImportNo, ProcessedCount, DuplicateCount, ErrorCount);
        exit(ProcessedCount);
    end;

    /// Botao unico: cria o que falta, atualiza o que existe, preenche os
    /// campos nativos e vincula Ativo/Cliente. Cada etapa e idempotente,
    /// entao rodar de novo nao duplica nada.
    procedure Synchronize(ImportNo: Integer): Integer
    var
        Created: Integer;
        Updated: Integer;
        CustomersCreated: Integer;
        CustomersUpdated: Integer;
        Linked: Integer;
    begin
        CheckConfiguration();

        Created := ProcessImport(ImportNo);
        CustomersCreated := CreateMissingCustomers(ImportNo);
        CustomersUpdated := UpdateCustomers(ImportNo);
        Updated := UpdateContractsAndVehicles(ImportNo);
        Linked := LinkFixedAssets(ImportNo);
        // Depois de vincular, o ativo precisa do cliente e os lancamentos
        // precisam dos tres campos para as somas por contrato funcionarem.
        SyncLedgerLinks(ImportNo);

        LastResultText := StrSubstNo(SyncResultTxt,
            ImportNo, Created, Updated, CustomersCreated, CustomersUpdated, Linked);
        exit(Created + Updated);
    end;

    /// Falha cedo e com mensagem util: sem o Setup e as series, cada linha
    /// estoura no OnInsert e o usuario so ve "nada foi criado".
    local procedure CheckConfiguration()
    var
        Setup: Record "FMSBR Kinto Setup";
        NoSeries: Record "No. Series";
    begin
        if not Setup.Get() then
            Error(SetupMissingErr);

        if Setup."Contract Nos." = '' then
            Error(ContractSeriesErr);
        if not NoSeries.Get(Setup."Contract Nos.") then
            Error(ContractSeriesNotFoundErr, Setup."Contract Nos.");

        if Setup."Vehicle Nos." = '' then
            Error(VehicleSeriesErr);
        if not NoSeries.Get(Setup."Vehicle Nos.") then
            Error(VehicleSeriesNotFoundErr, Setup."Vehicle Nos.");
    end;

    /// Processa uma linha. Escrita permitida: NAO e TryFunction.
    /// Devolve false quando houve erro (a mensagem fica em LastErrorText).
    local procedure ProcessLine(var SourceBuffer: Record "FMSBR 2E Import Buffer"): Boolean
    var
        Contract: Record "FMSBR Contract";
        Vehicle: Record "FMSBR Vehicle";
        ContractNo: Code[20];
    begin
        if not TryGetOrCreateContract(SourceBuffer, Contract) then
            exit(false);

        if not TryGetOrCreateVehicle(SourceBuffer, Contract, Vehicle) then
            exit(false);

        SourceBuffer."Contract No." := Contract."No.";
        SourceBuffer."Vehicle No." := Vehicle."No.";
        exit(true);
    end;

    /// A parte que pode falhar, isolada em TryFunction SEM escrita propria:
    /// quem grava e a procedure chamada, e o erro e capturado pelo chamador.
    [TryFunction]
    local procedure TryGetOrCreateContract(SourceBuffer: Record "FMSBR 2E Import Buffer"; var Contract: Record "FMSBR Contract")
    begin
        GetOrCreateContract(SourceBuffer, Contract);
    end;

    [TryFunction]
    local procedure TryGetOrCreateVehicle(SourceBuffer: Record "FMSBR 2E Import Buffer"; var Contract: Record "FMSBR Contract"; var Vehicle: Record "FMSBR Vehicle")
    begin
        GetOrCreateVehicle(SourceBuffer, Contract, Vehicle);
    end;

    local procedure LastErrorText(): Text
    begin
        exit(GetLastErrorText());
    end;

    /// Texto do ultimo processamento, para a pagina exibir.
    procedure GetLastResultText(): Text
    begin
        exit(LastResultText);
    end;

    /// Verdadeiro se esta linha e a mais recente para Codigo+Item+Placa.
    local procedure IsLatestLineForKey(SourceLine: Record "FMSBR 2E Import Buffer"; var WinnerLine: Record "FMSBR 2E Import Buffer"): Boolean
    begin
        WinnerLine.SetRange("2E Contract Code", SourceLine."2E Contract Code");
        WinnerLine.SetRange("2E Item No.", SourceLine."2E Item No.");
        WinnerLine.SetRange("2E Plate", SourceLine."2E Plate");
        WinnerLine.SetLoadFields("2E Created At", "Line No.");

        if not WinnerLine.FindSet() then begin
            Clear(WinnerLine);
            exit(true);
        end;

        repeat
            if WinnerLine."Line No." = SourceLine."Line No." then
                continue;

            if WinnerLine."2E Created At" > SourceLine."2E Created At" then begin
                Clear(WinnerLine);
                exit(false);
            end;

            if (WinnerLine."2E Created At" = SourceLine."2E Created At") and
               (WinnerLine."Line No." > SourceLine."Line No.") then begin
                Clear(WinnerLine);
                exit(false);
            end;
        until WinnerLine.Next() = 0;

        WinnerLine.Find();
        exit(true);
    end;

    local procedure GetOrCreateContract(SourceLine: Record "FMSBR 2E Import Buffer"; var Contract: Record "FMSBR Contract"): Code[20]
    begin
        if ExternalContractNoExists(SourceLine."2E Contract Code", Contract."No.") then begin
            Contract.Get(Contract."No.");
            exit(Contract."No.");
        end;

        Contract.Init();
        Contract."2E Contract Code" := SourceLine."2E Contract Code";
        Contract.Description := CopyStr(SourceLine."2E Customer Name", 1, 100);
        // Par de datas da mesma linha, gravado direto: sem Validate cruzado.
        Contract."Start Date" := SourceLine."2E Contract Opening Date";
        Contract."End Date" := SourceLine."2E Contract End Date";
        Contract.Insert(true);

        exit(Contract."No.");
    end;

    local procedure ExternalContractNoExists(ExternalNo: Integer; var FoundNo: Code[20]): Boolean
    var
        Contract: Record "FMSBR Contract";
    begin
        Contract.SetRange("2E Contract Code", ExternalNo);
        Contract.SetLoadFields("No.");
        if Contract.FindFirst() then begin
            FoundNo := Contract."No.";
            exit(true);
        end;
        exit(false);
    end;

    /// Copia o espelho 2E para os campos nativos que as paginas mostram.
    /// O espelho guarda a planilha crua; os nativos sao o dado de trabalho.
    local procedure MapNativeFields(var Vehicle: Record "FMSBR Vehicle")
    begin
        CopyNativeFields(
            Vehicle,
            Vehicle."2E Plate", Vehicle."2E Chassi", Vehicle."2E Model",
            Vehicle."2E Make", Vehicle."2E Driver", Vehicle."2E Status");
    end;

    /// Mesmo mapeamento, lendo do staging (usado no backfill, em que o
    /// veiculo ja esta gravado e pode ter os campos 2E desatualizados).
    local procedure MapNativeFields(SourceLine: Record "FMSBR 2E Import Buffer"; var Vehicle: Record "FMSBR Vehicle")
    begin
        CopyNativeFields(
            Vehicle,
            SourceLine."2E Plate", SourceLine."2E Chassi", SourceLine."2E Model",
            SourceLine."2E Make", SourceLine."2E Driver", SourceLine."2E Status");
    end;

    local procedure CopyNativeFields(var Vehicle: Record "FMSBR Vehicle"; PlateIn: Code[20]; ChassiIn: Code[30]; ModelIn: Text[100]; MakeIn: Text[50]; DriverIn: Text[150]; StatusIn: Text[30])
    var
        Plate: Code[20];
    begin
        Plate := CopyStr(PlateIn, 1, 20);
        VehicleMgt.NormalizePlateOnly(Plate);
        Vehicle.Plate := Plate;

        Vehicle.Chassi := ChassiIn;
        Vehicle.Model := CopyStr(ModelIn, 1, 100);
        if Vehicle.Model = '' then
            Vehicle.Model := CopyStr(MakeIn, 1, 100);
        Vehicle."Vehicle User" := CopyStr(DriverIn, 1, 150);
        Vehicle."Vehicle Status" := MapStatus(StatusIn);
    end;

    /// O 2E tem status proprio; traduz para o enum de frota. Sem match,
    /// mantem Available Vehicles (o default do OnInsert).
    local procedure MapStatus(Status2E: Text[30]): Enum "FMSBR Fixed Asset Status"
    begin
        case UpperCase(CopyStr(Status2E, 1, 30)) of
            'ATIVO':
                exit(Enum::"FMSBR Fixed Asset Status"::Active);
            'DEVOLVIDO':
                exit(Enum::"FMSBR Fixed Asset Status"::"End Contract");
            'CANCELADO':
                exit(Enum::"FMSBR Fixed Asset Status"::Cancelled);
            'VENDIDO':
                exit(Enum::"FMSBR Fixed Asset Status"::Sold);
            'ROUBADO', 'FURTADO':
                exit(Enum::"FMSBR Fixed Asset Status"::Stolen);
            'PERDATOTAL', 'PERDA TOTAL':
                exit(Enum::"FMSBR Fixed Asset Status"::"Total Loss");
            'EXCLUIDO', 'EXCLUÍDO':
                exit(Enum::"FMSBR Fixed Asset Status"::Cancelled);
            'CADASTRADO':
                exit(Enum::"FMSBR Fixed Asset Status"::"Available Vehicles");
        end;
        exit(Enum::"FMSBR Fixed Asset Status"::"Available Vehicles");
    end;

    local procedure GetOrCreateVehicle(SourceLine: Record "FMSBR 2E Import Buffer"; var Contract: Record "FMSBR Contract"; var Vehicle: Record "FMSBR Vehicle"): Code[20]
    var
        FoundNo: Code[20];
    begin
        if VehicleExists(SourceLine."2E Plate", FoundNo) then begin
            Vehicle.Get(FoundNo);
            UpdateVehicleFromLine(SourceLine, Contract, Vehicle);
            exit(Vehicle."No.");
        end;

        Vehicle.Init();
        Vehicle."2E Plate" := SourceLine."2E Plate";
        Vehicle."2E Chassi" := SourceLine."2E Chassi";
        Vehicle."2E Renavam" := SourceLine."2E Renavam";
        Vehicle."2E Contract Code" := SourceLine."2E Contract Code";
        Vehicle."2E Item No." := SourceLine."2E Item No.";
        Vehicle."2E Monthly Value" := SourceLine."2E Monthly Value";
        Vehicle."2E Status" := SourceLine."2E Status";
        Vehicle."2E Make" := SourceLine."2E Make";
        Vehicle."2E Model" := SourceLine."2E Model";
        Vehicle."2E Color" := SourceLine."2E Color";
        Vehicle."2E Driver" := SourceLine."2E Driver";
        Vehicle."2E Driver Email" := SourceLine."2E Driver Email";
        Vehicle."2E VIP" := SourceLine."2E VIP";
        Vehicle."2E Tracker" := SourceLine."2E Tracker";
        Vehicle."2E Armored" := SourceLine."2E Armored";
        Vehicle."2E Insurance Spec" := SourceLine."2E Insurance Spec";
        Vehicle."2E Registration State" := SourceLine."2E Registration State";
        Vehicle."2E Vehicle Branch" := SourceLine."2E Vehicle Branch";
        Vehicle."2E Segment" := SourceLine."2E Segment";
        Vehicle."2E Adjustment Frequency" := SourceLine."2E Adjustment Frequency";
        Vehicle."2E Sales Channel" := SourceLine."2E Sales Channel";
        Vehicle."2E Renewal" := SourceLine."2E Renewal";
        Vehicle."2E Termination Type" := SourceLine."2E Termination Type";
        Vehicle."2E Return Checklist" := SourceLine."2E Return Checklist";
        Vehicle."2E Pickup Date" := SourceLine."2E Pickup Date";
        Vehicle."2E Yard Delivery Date" := SourceLine."2E Yard Delivery Date";
        Vehicle."2E Next Adjustment Date" := SourceLine."2E Next Adjustment Date";
        Vehicle."2E Return Date" := SourceLine."2E Return Date";
        Vehicle."2E Status Change At" := SourceLine."2E Status Change At";
        Vehicle."2E Previous Contract End Date" := SourceLine."2E Previous Contract End Date";
        Vehicle."2E Current Contract End Date" := SourceLine."2E Current Contract End Date";
        Vehicle."2E Customer Group" := SourceLine."2E Customer Group";
        Vehicle."2E Main CNPJ" := SourceLine."2E Main CNPJ";
        Vehicle."2E Branch CNPJ" := SourceLine."2E Branch CNPJ";
        Vehicle."2E Prospect Document" := SourceLine."2E Prospect Document";
        // Contract No. direto (o OnValidate dele chamaria UpdateFromContract,
        // mas o veiculo ainda nao existe); as datas vem do contrato ja gravado.
        Vehicle."Contract No." := Contract."No.";
        Vehicle."Contract Start Date" := Contract."Start Date";
        Vehicle."Contract End Date" := Contract."End Date";
        MapNativeFields(Vehicle);
        Vehicle.Insert(true);

        exit(Vehicle."No.");
    end;

    local procedure VehicleExists(Plate: Code[20]; var FoundNo: Code[20]): Boolean
    var
        Vehicle: Record "FMSBR Vehicle";
    begin
        Vehicle.SetRange("2E Plate", Plate);
        Vehicle.SetLoadFields("No.");
        if Vehicle.FindFirst() then begin
            FoundNo := Vehicle."No.";
            exit(true);
        end;
        exit(false);
    end;

    /// Leva o espelho 2E para os campos nativos de todo veiculo ja criado,
    /// sem depender do contrato. Idempotente: so grava o que muda.
    local procedure BackfillVehicleNativeFields(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        Vehicle: Record "FMSBR Vehicle";
        UpdatedCount: Integer;
    begin
        Buffer.SetRange("Import No.", ImportNo);
        // Sem SetLoadFields: o laco grava e MapNativeFields le varios campos.
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if (Buffer."2E Plate" = '') or (not IsLatestLineForKey(Buffer, TempLine)) then
                continue;

            if VehicleExists(Buffer."2E Plate", Vehicle."No.") then
                if Vehicle.Get(Vehicle."No.") then begin
                    MapNativeFields(Buffer, Vehicle);
                    Vehicle.Modify(true);
                    UpdatedCount += 1;
                end;
        until Buffer.Next() = 0;

        exit(UpdatedCount);
    end;

    /// O mesmo veiculo pode servir a contratos consecutivos (931 placas no
    /// extrato). O veiculo aponta para o contrato vigente mais recente, pela
    /// data de abertura; empate resolve pela linha mais nova.
    local procedure UpdateVehicleFromLine(SourceLine: Record "FMSBR 2E Import Buffer"; var Contract: Record "FMSBR Contract"; var Vehicle: Record "FMSBR Vehicle")
    var
        CurrentContract: Record "FMSBR Contract";
    begin
        if Vehicle."Contract No." <> '' then begin
            if CurrentContract.Get(Vehicle."Contract No.") then
                if CurrentContract."Start Date" > Contract."Start Date" then
                    exit;
        end;

        Vehicle."2E Contract Code" := SourceLine."2E Contract Code";
        Vehicle."2E Item No." := SourceLine."2E Item No.";
        Vehicle."2E Status" := SourceLine."2E Status";
        Vehicle."2E Monthly Value" := SourceLine."2E Monthly Value";
        Vehicle."2E Return Date" := SourceLine."2E Return Date";
        Vehicle."2E Status Change At" := SourceLine."2E Status Change At";
        Vehicle."2E Termination Type" := SourceLine."2E Termination Type";
        Vehicle."2E Pickup Date" := SourceLine."2E Pickup Date";
        Vehicle."Contract No." := Contract."No.";
        Vehicle."Contract Start Date" := Contract."Start Date";
        Vehicle."Contract End Date" := Contract."End Date";
        MapNativeFields(Vehicle);
        Vehicle.Modify(true);
    end;


    // ================= Clientes =================

    /// Cria no BC os clientes que aparecem no 2E e ainda nao existem,
    /// usando a numeracao padrao de cliente do BC (o campo Customer Nos. do
    /// Sales Receivables Setup), com o nome vindo do 2E. Casa pelo nome
    /// exato antes de criar, para nao duplicar.
    procedure CreateMissingCustomers(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        Customer: Record Customer;
        CreatedCount: Integer;
    begin
        if not NoSeriesConfigured() then
            Error(CustomerNoSeriesErr);

        Buffer.SetRange("Import No.", ImportNo);
        Buffer.SetLoadFields("2E Customer Name", "2E Main CNPJ");
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if (Buffer."2E Customer Name" <> '') and
               (not CustomerNameExists(Buffer."2E Customer Name")) then begin
                Customer.Init();
                AssignCustomerNo(Customer);
                Customer.Name := CopyStr(Buffer."2E Customer Name", 1, 100);
                AssignCustomerPostingGroups(Customer);
                Customer.Insert(true);
                CreatedCount += 1;
            end;
        until Buffer.Next() = 0;

        exit(CreatedCount);
    end;

    /// Atualiza os clientes que ja existem: nome e grupos de registro que
    /// estejam vazios. Nao sobrescreve grupo que o usuario ja preencheu.
    procedure UpdateCustomers(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        Customer: Record Customer;
        Setup: Record "FMSBR Kinto Setup";
        UpdatedCount: Integer;
        HasSetup: Boolean;
    begin
        HasSetup := Setup.Get();

        Buffer.SetRange("Import No.", ImportNo);
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if Buffer."2E Customer Name" = '' then
                continue;

            Customer.SetRange(Name, CopyStr(Buffer."2E Customer Name", 1, 100));
            if Customer.FindFirst() then begin
                if (HasSetup) and (Customer."Customer Posting Group" = '') and
                   (Setup."Customer Posting Group" <> '') then begin
                    Customer.Validate("Customer Posting Group", Setup."Customer Posting Group");
                    Customer.Modify(true);
                    UpdatedCount += 1;
                end;
            end;
        until Buffer.Next() = 0;

        exit(UpdatedCount);
    end;

    local procedure NoSeriesConfigured(): Boolean
    var
        SalesSetup: Record "Sales & Receivables Setup";
    begin
        SalesSetup.Get();
        exit(SalesSetup."Customer Nos." <> '');
    end;

    /// Usa o mesmo caminho do BC: preenche a serie no cliente e deixa o
    /// OnInsert do Customer pegar o proximo numero.
    local procedure AssignCustomerNo(var Customer: Record Customer)
    var
        SalesSetup: Record "Sales & Receivables Setup";
        NoSeries: Codeunit "No. Series";
    begin
        SalesSetup.Get();
        Customer."No. Series" := SalesSetup."Customer Nos.";
        Customer."No." := NoSeries.GetNextNo(SalesSetup."Customer Nos.", WorkDate(), true);
    end;

    /// Sem os grupos de registro o cliente e criado mas nao consegue faturar.
    local procedure AssignCustomerPostingGroups(var Customer: Record Customer)
    var
        Setup: Record "FMSBR Kinto Setup";
    begin
        if not Setup.Get() then
            exit;

        if Setup."Customer Posting Group" <> '' then
            Customer.Validate("Customer Posting Group", Setup."Customer Posting Group");
        if Setup."Gen. Bus. Posting Group" <> '' then
            Customer.Validate("Gen. Bus. Posting Group", Setup."Gen. Bus. Posting Group");
    end;

    local procedure CustomerNameExists(CustomerName: Text): Boolean
    var
        Customer: Record Customer;
    begin
        Customer.SetRange(Name, CustomerName);
        Customer.SetLoadFields("No.");
        exit(not Customer.IsEmpty);
    end;

    /// Devolve o numero do cliente BC do nome vindo do 2E ('' se nao existir).
    procedure FindCustomerByName(CustomerName: Text): Code[20]
    var
        Customer: Record Customer;
    begin
        if CustomerName = '' then
            exit('');

        Customer.SetRange(Name, CustomerName);
        Customer.SetLoadFields("No.");
        if Customer.FindFirst() then
            exit(Customer."No.");

        exit('');
    end;

    // ================= Contrato e Veiculo =================

    /// Atualiza os registros ja criados de Contrato e Veiculo com os dados
    /// atuais do staging: nome/cliente do contrato, e no veiculo o
    /// contrato vigente, valor, status e datas.
    procedure UpdateContractsAndVehicles(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        Contract: Record "FMSBR Contract";
        Vehicle: Record "FMSBR Vehicle";
        UpdatedCount: Integer;
        LineErrorCount: Integer;
        LineError: Text;
    begin
        // Preenche Placa/Chassi/Modelo/Condutor/Status nos veiculos que ja
        // existem (os criados antes deste mapeamento nasceram sem eles).
        UpdatedCount := BackfillVehicleNativeFields(ImportNo);

        Buffer.SetRange("Import No.", ImportNo);
        // Sem SetLoadFields: este laco GRAVA (contrato/veiculo) e le varios
        // campos do 2E. Partial records em laco de escrita arrisca JIT load
        // e leitura inconsistente.
        if not Buffer.FindSet() then
            exit(UpdatedCount);

        repeat
            // Isolada: uma linha ruim nao pode abortar o lote. Antes, um par
            // de datas inconsistente derrubava a atualizacao inteira.
            Clear(LineError);
            if TryUpdateLine(Buffer, TempLine) then
                UpdatedCount += 1
            else
                LineErrorCount += 1;
        until Buffer.Next() = 0;

        LastResultText := StrSubstNo(UpdateResultTxt, ImportNo, UpdatedCount, LineErrorCount);
        exit(UpdatedCount);
    end;

    /// Atualiza UMA linha (verificando antes se ela e a vencedora da chave).
    [TryFunction]
    local procedure TryUpdateLine(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer")
    begin
        UpdateLine(Buffer, TempLine);
    end;

    local procedure UpdateLine(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer")
    var
        Contract: Record "FMSBR Contract";
        Vehicle: Record "FMSBR Vehicle";
        CustomerNo: Code[20];
    begin
        // So a linha vencedora de cada chave manda.
        if not IsLatestLineForKey(Buffer, TempLine) then
            exit;

        if not ExternalContractNoExists(Buffer."2E Contract Code", Contract."No.") then
            exit;
        if not Contract.Get(Contract."No.") then
            exit;

        if Buffer."2E Customer Name" <> '' then
            Contract.Description := CopyStr(Buffer."2E Customer Name", 1, 100);

        CustomerNo := FindCustomerByName(Buffer."2E Customer Name");
        if CustomerNo <> '' then
            Contract.Validate("Customer No.", CustomerNo);

        // A janela vem SEMPRE como par da mesma linha: validar uma data
        // contra a outra ja gravada estoura quando o contrato tem datas
        // diferentes entre linhas (1.472 dos 5.016 contratos da planilha).
        if Buffer."2E Contract Opening Date" <> 0D then
            Contract."Start Date" := Buffer."2E Contract Opening Date";
        if Buffer."2E Contract End Date" <> 0D then
            Contract."End Date" := Buffer."2E Contract End Date";
        Contract.Modify(true);

        if VehicleExists(Buffer."2E Plate", Vehicle."No.") then
            if Vehicle.Get(Vehicle."No.") then
                UpdateVehicleFromLine(Buffer, Contract, Vehicle);
    end;

    // ================= Ativo Fixo =================

    /// Acha o Ativo Fixo pela Placa ou pelo Chassi e grava nele o numero do
    /// contrato (e o numero do veiculo) do 2E. Idempotente e isolada por
    /// linha: um ativo com placa fora do padrao nao aborta o lote.
    procedure LinkFixedAssets(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        LinkedCount: Integer;
        ErrorCount: Integer;
    begin
        Buffer.SetRange("Import No.", ImportNo);
        // Sem SetLoadFields: o laco escreve no Ativo e le placa/chassi/contrato.
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if TryLinkLine(Buffer, TempLine) then
                LinkedCount += 1
            else
                ErrorCount += 1;
        until Buffer.Next() = 0;

        LastResultText := StrSubstNo(LinkResultTxt, ImportNo, LinkedCount, ErrorCount);
        exit(LinkedCount);
    end;

    [TryFunction]
    local procedure TryLinkLine(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer")
    begin
        LinkLine(Buffer, TempLine);
    end;

    local procedure LinkLine(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer")
    var
        Contract: Record "FMSBR Contract";
        Vehicle: Record "FMSBR Vehicle";
        FixedAsset: Record "Fixed Asset";
    begin
        if not IsLatestLineForKey(Buffer, TempLine) then
            exit;

        if not FindFixedAsset(Buffer."2E Plate", Buffer."2E Chassi", FixedAsset) then
            exit;

        if not ExternalContractNoExists(Buffer."2E Contract Code", Contract."No.") then
            exit;
        if not Contract.Get(Contract."No.") then
            exit;

        // Grava os vinculos direto: Validate aqui pode disparar o OnValidate
        // do Ativo e falhar por placa fora do padrao, derrubando o lote todo.
        FixedAsset."FMSBR Contract No." := Contract."No.";
        if Contract."Customer No." <> '' then
            FixedAsset."FMSBR Customer No." := Contract."Customer No.";

        if VehicleExists(Buffer."2E Plate", Vehicle."No.") then
            if Vehicle.Get(Vehicle."No.") then begin
                FixedAsset."FMSBR Vehicle No." := Vehicle."No.";
                // Fecha o ciclo: o veiculo aponta para o Ativo.
                if Vehicle."FA No." <> FixedAsset."No." then begin
                    Vehicle."FA No." := FixedAsset."No.";
                    Vehicle.Modify(true);
                end;
            end;

        FixedAsset.Modify(true);
    end;

    /// Percorre os lancamentos do ativo e leva Contrato, Veiculo e Cliente
    /// do Ativo para o movimento. Necessario porque lancamentos postados
    /// antes desta versao nasceram sem esses campos: sem isso, somar por
    /// contrato no Ativo nao acha nada.
    procedure SyncLedgerLinks(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        FixedAsset: Record "Fixed Asset";
        UpdatedEntries: Integer;
        AssetsWithEntries: Integer;
        UpdatedCount: Integer;
        ErrorCount: Integer;
        FirstErrorTxt: Text;
    begin
        Buffer.SetRange("Import No.", ImportNo);
        if not Buffer.FindSet() then
            exit(0);

        repeat
            // Isolado por ativo: um ativo que falhe (permissao, dado) nao
            // aborta os outros 18 mil. A escrita fica fora do TryFunction.
            if TrySyncAsset(Buffer, TempLine, UpdatedEntries) then begin
                if UpdatedEntries > 0 then begin
                    AssetsWithEntries += 1;
                    UpdatedCount += UpdatedEntries;
                end;
            end
            else begin
                ErrorCount += 1;
                // Guarda o primeiro erro real: sem isso o usuario so ve o
                // contador e nao consegue me dizer o que falhou.
                if FirstErrorTxt = '' then
                    FirstErrorTxt := CopyStr(GetLastErrorText(), 1, 250);
            end;
        until Buffer.Next() = 0;

        LastResultText := StrSubstNo(SyncEntriesTxt, ImportNo, AssetsWithEntries, UpdatedCount, ErrorCount);
        if FirstErrorTxt <> '' then
            LastResultText += ' ' + StrSubstNo(FirstErrorLabel, FirstErrorTxt);
        exit(UpdatedCount);
    end;

    [TryFunction]
    local procedure TrySyncAsset(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer"; var UpdatedEntries: Integer)
    begin
        UpdatedEntries := SyncOneAsset(Buffer, TempLine);
    end;

    local procedure SyncOneAsset(Buffer: Record "FMSBR 2E Import Buffer"; var TempLine: Record "FMSBR 2E Import Buffer"): Integer
    var
        FixedAsset: Record "Fixed Asset";
    begin

        if not IsLatestLineForKey(Buffer, TempLine) then
            exit(0);

        if not FindFixedAsset(Buffer."2E Plate", Buffer."2E Chassi", FixedAsset) then
            exit(0);
        if not FixedAsset.Get(FixedAsset."No.") then
            exit(0);

        // O ativo precisa estar com os vinculos certos antes de propagar.
        RefreshFixedAssetLinks(FixedAsset);

        if (FixedAsset."FMSBR Contract No." = '') and
           (FixedAsset."FMSBR Vehicle No." = '') then
            exit(0);

        exit(SyncEntriesOfAsset(FixedAsset));
    end;

    /// Atualiza Contrato, Veiculo e Cliente do ativo a partir do veiculo
    /// (que aponta para o contrato) e do contrato (que tem o cliente).
    procedure RefreshFixedAssetLinks(var FixedAsset: Record "Fixed Asset")
    var
        Vehicle: Record "FMSBR Vehicle";
        Contract: Record "FMSBR Contract";
        Changed: Boolean;
    begin
        // Veiculo pelo vinculo direto; se nao houver, pela placa/chassi.
        if not (Vehicle.Get(FixedAsset."FMSBR Vehicle No.")) then
            if not FindVehicleByPlateOrChassi(FixedAsset, Vehicle) then
                Clear(Vehicle);

        if Vehicle."No." <> '' then begin
            if FixedAsset."FMSBR Vehicle No." <> Vehicle."No." then begin
                FixedAsset."FMSBR Vehicle No." := Vehicle."No.";
                Changed := true;
            end;
            if (FixedAsset."FMSBR Contract No." <> Vehicle."Contract No.") and
               (Vehicle."Contract No." <> '') then begin
                FixedAsset."FMSBR Contract No." := Vehicle."Contract No.";
                Changed := true;
            end;
        end;

        if (FixedAsset."FMSBR Contract No." <> '') and
           Contract.Get(FixedAsset."FMSBR Contract No.") then
            if (Contract."Customer No." <> '') and
               (FixedAsset."FMSBR Customer No." <> Contract."Customer No.") then begin
                FixedAsset."FMSBR Customer No." := Contract."Customer No.";
                Changed := true;
            end;

        if Changed then
            FixedAsset.Modify(true);
    end;

    local procedure FindVehicleByPlateOrChassi(FixedAsset: Record "Fixed Asset"; var Vehicle: Record "FMSBR Vehicle"): Boolean
    begin
        if FixedAsset."FMSBR Plate" <> '' then begin
            Vehicle.SetRange("Plate", FixedAsset."FMSBR Plate");
            Vehicle.SetLoadFields("No.");
            if Vehicle.FindFirst() then begin
                Vehicle.Get(Vehicle."No.");
                exit(true);
            end;
        end;

        Vehicle.Reset();
        if FixedAsset."FMSBR Chassi" <> '' then begin
            Vehicle.SetRange("Chassi", FixedAsset."FMSBR Chassi");
            Vehicle.SetLoadFields("No.");
            if Vehicle.FindFirst() then begin
                Vehicle.Get(Vehicle."No.");
                exit(true);
            end;
        end;

        exit(false);
    end;

    /// Grava os tres campos nos lancamentos do ativo que estiverem diferentes.
    local procedure SyncEntriesOfAsset(FixedAsset: Record "Fixed Asset"): Integer
    var
        FALedgerEntry: Record "FA Ledger Entry";
        UpdatedCount: Integer;
    begin
        FALedgerEntry.SetRange("FA No.", FixedAsset."No.");
        if not FALedgerEntry.FindSet() then
            exit(0);

        repeat
            if (FALedgerEntry."FMSBR Contract No." <> FixedAsset."FMSBR Contract No.") or
               (FALedgerEntry."FMSBR Vehicle No." <> FixedAsset."FMSBR Vehicle No.") or
               (FALedgerEntry."FMSBR Customer No." <> FixedAsset."FMSBR Customer No.") then begin
                FALedgerEntry."FMSBR Contract No." := FixedAsset."FMSBR Contract No.";
                FALedgerEntry."FMSBR Vehicle No." := FixedAsset."FMSBR Vehicle No.";
                FALedgerEntry."FMSBR Customer No." := FixedAsset."FMSBR Customer No.";
                FALedgerEntry.Modify(true);
                UpdatedCount += 1;
            end;
        until FALedgerEntry.Next() = 0;

        exit(UpdatedCount);
    end;

    local procedure FindFixedAsset(Plate: Code[20]; Chassi: Code[30]; var FixedAsset: Record "Fixed Asset"): Boolean
    begin
        if Plate <> '' then begin
            FixedAsset.SetRange("FMSBR Plate", Plate);
            FixedAsset.SetLoadFields("No.");
            if FixedAsset.FindFirst() then
                exit(true);
        end;

        FixedAsset.Reset();
        if Chassi <> '' then begin
            FixedAsset.SetRange("FMSBR Chassi", Chassi);
            FixedAsset.SetLoadFields("No.");
            if FixedAsset.FindFirst() then
                exit(true);
        end;

        exit(false);
    end;

    var
        NoLinesErr: Label 'Import batch %1 has no lines to process.', Comment = '%1 = import no.';
        MissingContractCodeErr: Label 'The 2E contract code is missing in the line.';
        MissingPlateErr: Label 'The plate is missing in the line.';
        DuplicateKeyErr: Label 'Duplicate of a more recent line for the same contract, item and plate.';
        SetupMissingErr: Label 'The Kinto Setup record does not exist. Open the Kinto Setup page, fill the fields and save it before processing.';
        ContractSeriesErr: Label 'The Contract Nos. series is empty in the Kinto Setup page.';
        ContractSeriesNotFoundErr: Label 'The No. Series %1 (Contract Nos.) does not exist.', Comment = '%1 = no. series code';
        VehicleSeriesErr: Label 'The Vehicle Nos. series is empty in the Kinto Setup page.';
        VehicleSeriesNotFoundErr: Label 'The No. Series %1 (Vehicle Nos.) does not exist.', Comment = '%1 = no. series code';
        SyncResultTxt: Label 'Batch %1: %2 created, %3 updated, %4 customer(s) created, %5 customer(s) updated, %6 fixed asset(s) linked.', Comment = '%1 = import no., %2 = created, %3 = updated, %4 = customers created, %5 = customers updated, %6 = fixed assets linked';
        FirstErrorLabel: Label 'First error: %1', Comment = '%1 = error text';
        SyncEntriesTxt: Label 'Batch %1: %2 fixed asset(s) with entries updated, %3 ledger entry(ies) changed, %4 with error.', Comment = '%1 = import no., %2 = assets, %3 = entries, %4 = errors';
        LinkResultTxt: Label 'Batch %1: %2 fixed asset(s) linked, %3 with error.', Comment = '%1 = import no., %2 = linked, %3 = errors';
        UpdateResultTxt: Label 'Batch %1: %2 line(s) updated, %3 with error.', Comment = '%1 = import no., %2 = updated, %3 = errors';
        ResultTxt: Label 'Batch %1: %2 line(s) processed, %3 duplicate(s) skipped, %4 with error.', Comment = '%1 = import no., %2 = processed, %3 = duplicates, %4 = errors';
        LastResultText: Text;
        VehicleMgt: Codeunit "FMSBR Vehicle Mgt";
        CustomerNoSeriesErr: Label 'The Customer Nos. series is not set up in Sales & Receivables Setup.';
}
