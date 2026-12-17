pageextension 62000 "FMSBR Fixed Asset Card Ext" extends "Fixed Asset Card"
{
    layout
    {
        addafter(General)
        {
            group(Kinto)
            {
                Caption = 'Kinto';
                field("FMSBR Vehicle Status"; Rec."FMSBR Vehicle Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the vehicle.';
                }

                field("FMSBR Model"; Rec."FMSBR Model")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the model of the fixed asset.';
                }
                field("FMSBR Invoice Number"; Rec."FMSBR Invoice Number")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the invoice number related to the fixed asset.';
                }
                field("FMSBR Chassi"; Rec."FMSBR Chassi")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the chassi number of the fixed asset.';
                }
                field("FMSBR Plate"; Rec."FMSBR Plate")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the license plate of the fixed asset.';
                }
                field("FMSBR Vehicle User"; Rec."FMSBR Vehicle User")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user of the vehicle.';
                }
                field("FMSBR Comments"; Rec."FMSBR Comments")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies comments related to the fixed asset.';
                }
                field("FMSBR Period"; Rec."FMSBR Period")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the period of the vehicle.';
                }
                field("FMSBR Years"; Rec."FMSBR Years")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of years.';
                }
                field("FMSBR Armored"; Rec."FMSBR Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the fixed asset is armored.';
                }
                field("FMSBR Invoice Number Armored"; Rec."FMSBR Invoice Number Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the invoice number for the armored vehicle.';
                }
                field("FMSBR Amount Armored"; Rec."FMSBR Amount Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the armored amount.';
                }
                field("FMSBR Date Armored"; Rec."FMSBR Date Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the vehicle was armored.';
                }
                field("FMSBR Profit/Loss"; Rec."FMSBR Profit/Loss")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the profit or loss amount.';
                }
                field("FMSBR RV Provision"; Rec."FMSBR RV Provision")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the residual value provision.';
                }
                field("FMSBR Sold Price"; Rec."FMSBR Sold Price")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the selling price of the vehicle.';
                }
                field("FMSBR Residual Value"; Rec."FMSBR Residual Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the residual value of the vehicle.';
                }
                field("FMSBR Contract Start Date"; Rec."FMSBR Contract Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the start date of the contract.';
                }
                field("FMSBR Contract End Date"; Rec."FMSBR Contract End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the end date of the contract.';
                }
                field("FMSBR Devolution Date"; Rec."FMSBR Devolution Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the vehicle was returned.';
                }

            }
            group("Kinto Status Dates")
            {
                Caption = 'Kinto - Status Dates';
                field("FMSBR Available Vehicles Date"; Rec."FMSBR Available Vehicles Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Available Vehicles.';
                }
                field("FMSBR Active Date"; Rec."FMSBR Active Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Active.';
                }
                field("FMSBR Cancelled Date"; Rec."FMSBR Cancelled Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Cancelled.';
                }
                field("FMSBR Sold Date"; Rec."FMSBR Sold Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Sold.';
                }
                field("FMSBR Stolen Date"; Rec."FMSBR Stolen Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Stolen.';
                }
                field("FMSBR Total Loss Date"; Rec."FMSBR Total Loss Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Total Loss.';
                }
                field("FMSBR Loss Salvado Date"; Rec."FMSBR Loss Salvado Date")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the last date the vehicle status was Total Loss/Salvado.';
                }
            }
        }
    }
}
