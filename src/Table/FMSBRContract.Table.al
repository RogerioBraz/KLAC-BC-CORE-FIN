table 62200 "FMSBR Contract"
{
    Caption = 'Contract';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
        }
        field(10; "Description"; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(20; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            DataClassification = CustomerContent;
            TableRelation = Customer;

            trigger OnValidate()
            begin
                "Customer No." := UpperCase("Customer No.");
            end;
        }
        field(21; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.Name where("No." = field("Customer No.")));
        }
        field(30; "Start Date"; Date)
        {
            Caption = 'Start Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                CheckDateInterval();
            end;
        }
        field(25; "2E Contract Code"; Integer)
        {
            Caption = '2E Contract Code';
            DataClassification = CustomerContent;
        }
        // --- Valor do ativo: mesmo conceito do Inventory do Item ---
        // FlowFilter filtra; os FlowFields somam a tabela de LANCAMENTO
        // (FA Ledger Entry, campo Amount), somando por Contrato No. dos
        // veiculos do contrato. A fonte e campo NORMAL gravado pelo BC, nao
        // um FlowField meu, entao nao ha FlowField sobre FlowField.
        field(40; "Depreciation Book Filter"; Code[20])
        {
            Caption = 'Depreciation Book Filter';
            FieldClass = FlowFilter;
            TableRelation = "Depreciation Book";
            ToolTip = 'Limits the asset values below to one depreciation book. Leave it empty to consider every book.';
        }
        field(41; "Asset Acquisition Cost"; Decimal)
        {
            Caption = 'Asset Acquisition Cost';
            FieldClass = FlowField;
            // Mesmo criterio do veiculo (formula do 'Acquisition Cost' do livro).
            CalcFormula = sum("FA Ledger Entry".Amount where("FMSBR Contract No." = field("No."),
                                                            "Depreciation Book Code" = field("Depreciation Book Filter"),
                                                            "FA Posting Category" = const(" "),
                                                            "FA Posting Type" = const("Acquisition Cost")));
            AutoFormatType = 0;
            Editable = false;
            decimalPlaces = 0 : 5;
        }
        field(42; "Asset Book Value"; Decimal)
        {
            Caption = 'Asset Book Value';
            FieldClass = FlowField;
            // Mesmo criterio do veiculo (formula do 'Book Value' do livro).
            CalcFormula = sum("FA Ledger Entry".Amount where("FMSBR Contract No." = field("No."), "Depreciation Book Code" = field("Depreciation Book Filter"), "Part of Book Value" = const(true)));
            AutoFormatType = 0;
            Editable = false;
            decimalPlaces = 0 : 5;
        }
        field(43; "Vehicle Count"; Integer)
        {
            Caption = 'Vehicles';
            FieldClass = FlowField;
            CalcFormula = count("FMSBR Vehicle" where("Contract No." = field("No.")));
        }
        field(31; "End Date"; Date)
        {
            Caption = 'End Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                CheckDateInterval();
            end;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Customer; "Customer No.", "End Date")
        {
        }
        key("2E Contract Code"; "2E Contract Code")
        {
        }
    }

    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := GetNextContractNo();
    end;

    /// O Setup e uma variavel de tabela: sem Get() ela esta vazia e o
    /// GetNextContractNo lia "Contract Nos." em branco, estourando
    /// "series not configured" em TODA insercao.
    local procedure GetNextContractNo(): Code[20]
    begin
        if not Setup.Get() then
            Error(SetupMissingErr);

        exit(Setup.GetNextContractNo());
    end;

    trigger OnModify()
    begin
        UpdateVehiclesContractDates();
    end;

    trigger OnRename()
    var
        Vehicle: Record "FMSBR Vehicle";
    begin
        // Contrato renomeado: o vínculo do veículo aponta para o No., então
        // precisa acompanhar, senão o veículo fica órfão.
        Vehicle.SetRange("Contract No.", xRec."No.");
        Vehicle.SetLoadFields("Contract No.");
        if Vehicle.FindSet() then
            repeat
                Vehicle.Validate("Contract No.", "No.");
                Vehicle.Modify(true);
            until Vehicle.Next() = 0;
    end;

    procedure UpdateVehiclesContractDates()
    var
        Vehicle: Record "FMSBR Vehicle";
    begin
        if (xRec."Start Date" = "Start Date") and (xRec."End Date" = "End Date") then
            exit;

        Vehicle.SetRange("Contract No.", "No.");
        Vehicle.SetLoadFields("Contract Start Date", "Contract End Date");
        if Vehicle.FindSet() then
            repeat
                Vehicle.Validate("Contract Start Date", "Start Date");
                Vehicle.Validate("Contract End Date", "End Date");
                Vehicle.Modify(true);
            until Vehicle.Next() = 0;
    end;

    procedure GetVehicleCount(): Integer
    var
        Vehicle: Record "FMSBR Vehicle";
    begin
        Vehicle.SetRange("Contract No.", "No.");
        exit(Vehicle.Count());
    end;

    local procedure CheckDateInterval()
    begin
        if ("Start Date" = 0D) or ("End Date" = 0D) then
            exit;

        if "End Date" < "Start Date" then
            Error(EndDateBeforeStartDateErr, "Start Date", "End Date");
    end;

    var
        Setup: Record "FMSBR Kinto Setup";
        SetupMissingErr: Label 'The Kinto Setup has not been configured. Open the Kinto Setup page, fill the No. Series and save it.';
        EndDateBeforeStartDateErr: Label 'The End Date (%2) cannot be earlier than the Start Date (%1).', Comment = '%1 = start date, %2 = end date';
}
