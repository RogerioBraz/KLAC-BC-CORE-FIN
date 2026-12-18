codeunit 62211 "FMSBR 2E Import to Master"
{
    // Converte as linhas do staging (FMSBR 2E Import Buffer) nos registros
    // definitivos: um FMSBR Contract por 2E Contract Code e um FMSBR Vehicle
    // por veiculo (placa/chassi). A chave de deduplicacao da planilha e
    // Codigo + Item + Placa; quando a mesma chave vem repetida, vale a linha
    // com a maior Data de Cadastro.

    procedure ProcessImport(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        TempLine: Record "FMSBR 2E Import Buffer";
        ProcessedCount: Integer;
    begin
        Buffer.SetRange("Import No.", ImportNo);
        if Buffer.IsEmpty then
            Error(NoLinesErr, ImportNo);

        Buffer.SetLoadFields("Contract No.", "Vehicle No.", Status, Processed,
                             "2E Contract Code", "2E Item No.", "2E Plate", "2E Created At");
        if not Buffer.FindSet() then
            exit(0);

        repeat
            if not Buffer.Processed then begin
                // Linha superada por outra mais recente da mesma chave: sai do
                // processo como duplicada, sem ser retentada (ja e definitivo).
                if not IsLatestLineForKey(Buffer, TempLine) then begin
                    Buffer.Status := Buffer.Status::Invalid;
                    Buffer.Processed := true;
                    Buffer."Error Message" := CopyStr(DuplicateKeyErr, 1, 250);
                    Buffer.Modify();
                end
                else
                    if TryProcessLine(Buffer) then begin
                        ProcessedCount += 1;
                        Buffer.Status := Buffer.Status::Processed;
                        Buffer.Processed := true;
                        Buffer."Error Message" := '';
                        Buffer.Modify();
                    end
                    else begin
                        // Erro de dado/configuracao: fica invalido e retentavel.
                        Buffer.Status := Buffer.Status::Invalid;
                        Buffer.Processed := false;
                        Buffer.Modify();
                    end;
            end;
        until Buffer.Next() = 0;

        exit(ProcessedCount);
    end;

    [TryFunction]
    local procedure TryProcessLine(var SourceBuffer: Record "FMSBR 2E Import Buffer")
    var
        Contract: Record "FMSBR Contract";
        Vehicle: Record "FMSBR Vehicle";
        ContractNo: Code[20];
        VehicleNo: Code[20];
    begin
        if SourceBuffer."2E Contract Code" = 0 then begin
            SourceBuffer."Error Message" := CopyStr(MissingContractCodeErr, 1, 250);
            exit;
        end;

        if SourceBuffer."2E Plate" = '' then begin
            SourceBuffer."Error Message" := CopyStr(MissingPlateErr, 1, 250);
            exit;
        end;

        ContractNo := GetOrCreateContract(SourceBuffer, Contract);
        VehicleNo := GetOrCreateVehicle(SourceBuffer, Contract, Vehicle);

        SourceBuffer."Contract No." := ContractNo;
        SourceBuffer."Vehicle No." := VehicleNo;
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
        Vehicle."Contract No." := Contract."No.";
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
        Vehicle.Validate("Contract Start Date", Contract."Start Date");
        Vehicle.Validate("Contract End Date", Contract."End Date");
        Vehicle.Modify(true);
    end;

    var
        NoLinesErr: Label 'Import batch %1 has no lines to process.', Comment = '%1 = import no.';
        MissingContractCodeErr: Label 'The 2E contract code is missing in the line.';
        MissingPlateErr: Label 'The plate is missing in the line.';
        DuplicateKeyErr: Label 'Duplicate of a more recent line for the same contract, item and plate.';
}
