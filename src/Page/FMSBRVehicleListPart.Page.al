page 62205 "FMSBR Vehicle ListPart"
{
    Caption = 'Vehicles';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "FMSBR Vehicle";
    CardPageId = "FMSBR Vehicle Card";
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vehicle number.';
                }
                field("Plate"; Rec."Plate")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the license plate of the vehicle.';
                }
                field("Model"; Rec."Model")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the model of the vehicle.';
                }
                field("Chassi"; Rec."Chassi")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the chassi number of the vehicle.';
                }
                field("Vehicle User"; Rec."Vehicle User")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user of the vehicle.';
                }
                field("Vehicle Status"; Rec."Vehicle Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the vehicle.';
                }
                field("FA No."; Rec."FA No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the fixed asset linked to the vehicle.';
                }
                field("Contract Start Date"; Rec."Contract Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the start date of the contract.';
                }
                field("Contract End Date"; Rec."Contract End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the end date of the contract.';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.CalcAssetValue();
    end;
}
