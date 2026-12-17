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
    }

    local procedure CheckDateInterval()
    begin
        if ("Start Date" = 0D) or ("End Date" = 0D) then
            exit;

        if "End Date" < "Start Date" then
            Error(EndDateBeforeStartDateErr, "Start Date", "End Date");
    end;

    var
        EndDateBeforeStartDateErr: Label 'The End Date (%2) cannot be earlier than the Start Date (%1).', Comment = '%1 = start date, %2 = end date';
}
