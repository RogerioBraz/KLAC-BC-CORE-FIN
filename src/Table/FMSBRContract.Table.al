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
        // --- Valor do ativo somado nos veiculos do contrato ---
        // Somas em campo NORMAL, calculadas em CalcAssetValues. Nao podem ser
        // FlowField: os campos de origem (do veiculo) sao calculados, e
        // FlowField sobre FlowField estoura a pagina ao abrir.
        field(40; "Depreciation Book Filter"; Code[20])
        {
            Caption = 'Depreciation Book Filter';
            FieldClass = FlowFilter;
            TableRelation = "Depreciation Book";
            ToolTip = 'Limits the asset values below to one depreciation book. Leave it empty to use the first book of each asset.';
        }
        field(41; "Asset Acquisition Cost"; Decimal)
        {
            Caption = 'Asset Acquisition Cost';
            AutoFormatType = 1;
            DataClassification = CustomerContent;
        }
        field(42; "Asset Book Value"; Decimal)
        {
            Caption = 'Asset Book Value';
            AutoFormatType = 1;
            DataClassification = CustomerContent;
        }
        field(43; "Vehicle Count"; Integer)
        {
            Caption = 'Vehicles';
            DataClassification = CustomerContent;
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

    /// Soma o valor dos veiculos do contrato. O filtro de livro do contrato e
    /// propagado para o filtro de cada veiculo antes de calcular.
    procedure CalcAssetValues()
    var
        Vehicle: Record "FMSBR Vehicle";
        BookFilter: Text;
    begin
        Clear("Asset Acquisition Cost");
        Clear("Asset Book Value");
        Clear("Vehicle Count");

        BookFilter := GetFilter("Depreciation Book Filter");

        Vehicle.SetRange("Contract No.", "No.");
        if Vehicle.FindSet() then
            repeat
                if BookFilter <> '' then
                    Vehicle.SetFilter("Depreciation Book Filter", BookFilter);
                Vehicle.CalcAssetValue();
                "Asset Acquisition Cost" += Vehicle."Asset Acquisition Cost";
                "Asset Book Value" += Vehicle."Asset Book Value";
                "Vehicle Count" += 1;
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
