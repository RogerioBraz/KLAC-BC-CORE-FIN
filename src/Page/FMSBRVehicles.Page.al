page 62203 "FMSBR Vehicles"
{
    Caption = 'Vehicles';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "FMSBR Vehicle";
    CardPageId = "FMSBR Vehicle Card";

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
                field("Contract No."; Rec."Contract No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract the vehicle belongs to.';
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
                field("Asset Acquisition Cost"; Rec."Asset Acquisition Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the acquisition cost of the fixed asset, read from the depreciation book.';
                }
                field("Asset Book Value"; Rec."Asset Book Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the book value of the fixed asset, read from the depreciation book.';
                }
                field("Asset Value Source"; Rec."Asset Value Source")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows which fixed asset and book supplied the values, or why no value was found.';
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
