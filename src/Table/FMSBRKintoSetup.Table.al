table 62201 "FMSBR Kinto Setup"
{
    Caption = 'Kinto Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "Contract Nos."; Code[20])
        {
            Caption = 'Contract Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(11; "Vehicle Nos."; Code[20])
        {
            Caption = 'Vehicle Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(20; "Customer Posting Group"; Code[20])
        {
            Caption = 'Customer Posting Group';
            DataClassification = CustomerContent;
            TableRelation = "Customer Posting Group";
        }
        field(22; "Depreciation Book Code"; Code[20])
        {
            Caption = 'Depreciation Book Code';
            DataClassification = CustomerContent;
            TableRelation = "Depreciation Book";
            ToolTip = 'Determines which depreciation book supplies the asset value used in the contract and vehicle control.';
        }
        field(21; "Gen. Bus. Posting Group"; Code[20])
        {
            Caption = 'Gen. Bus. Posting Group';
            DataClassification = CustomerContent;
            TableRelation = "Gen. Business Posting Group";
        }

        // --- Indicadores da Role Center (FlowFields, sem armazenamento) ---
        field(31; "Cue Contracts All"; Integer)
        {
            Caption = 'Contracts';
            FieldClass = FlowField;
            CalcFormula = count("FMSBR Contract");
        }
        field(32; "Cue Vehicles Active"; Integer)
        {
            Caption = 'Active vehicles';
            FieldClass = FlowField;
            CalcFormula = count("FMSBR Vehicle" where("Vehicle Status" = filter(2)));
        }
        field(33; "Cue Vehicles Available"; Integer)
        {
            Caption = 'Available vehicles';
            FieldClass = FlowField;
            CalcFormula = count("FMSBR Vehicle" where("Vehicle Status" = filter(1)));
        }
        field(34; "Cue Vehicles All"; Integer)
        {
            Caption = 'Vehicles';
            FieldClass = FlowField;
            CalcFormula = count("FMSBR Vehicle");
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        "Primary Key" := '';
    end;

    procedure GetNextContractNo(): Code[20]
    var
        NoSeries: Codeunit "No. Series";
    begin
        if "Contract Nos." = '' then
            Error(ContractNosMissingErr);

        exit(NoSeries.GetNextNo("Contract Nos.", WorkDate(), true));
    end;

    procedure GetNextVehicleNo(): Code[20]
    var
        NoSeries: Codeunit "No. Series";
    begin
        if "Vehicle Nos." = '' then
            Error(VehicleNosMissingErr);

        exit(NoSeries.GetNextNo("Vehicle Nos.", WorkDate(), true));
    end;

    var
        ContractNosMissingErr: Label 'The Contract Nos. series is not configured in the Kinto Setup.';
        VehicleNosMissingErr: Label 'The Vehicle Nos. series is not configured in the Kinto Setup.';
}
