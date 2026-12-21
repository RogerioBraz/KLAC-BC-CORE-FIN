page 62202 "FMSBR Kinto Setup"
{
    Caption = 'Kinto Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "FMSBR Kinto Setup";
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(CustomerDefaults)
            {
                Caption = 'Customer Defaults';

                field("Customer Posting Group"; Rec."Customer Posting Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer posting group applied to the customers created by the 2E import.';
                }
                field("Gen. Bus. Posting Group"; Rec."Gen. Bus. Posting Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the general business posting group applied to the customers created by the 2E import.';
                }
                field("Depreciation Book Code"; Rec."Depreciation Book Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies which depreciation book supplies the asset value used in the contract and vehicle control.';
                }
            }

            group(Numbering)
            {
                Caption = 'Numbering';

                field("Contract Nos."; Rec."Contract Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number series used for contract numbers.';
                }
                field("Vehicle Nos."; Rec."Vehicle Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number series used for vehicle numbers.';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then
            Rec.Init();
    end;
}
