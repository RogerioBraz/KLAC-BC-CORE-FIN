page 62204 "FMSBR Vehicle Card"
{
    Caption = 'Vehicle Card';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    SourceTable = "FMSBR Vehicle";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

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
                field("Contract Description"; Rec."Contract Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the contract, brought from the contract record.';
                }
                field("FA No."; Rec."FA No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the fixed asset linked to the vehicle.';
                }
                field("Vehicle Status"; Rec."Vehicle Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the vehicle.';
                }
            }

            group(Identification)
            {
                Caption = 'Identification';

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
                field("Invoice Number"; Rec."Invoice Number")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the invoice number related to the vehicle.';
                }
                field("Comments"; Rec."Comments")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies comments related to the vehicle.';
                    MultiLine = true;
                }
            }

            group(ArmoredService)
            {
                Caption = 'Armored Service';

                field("Armored"; Rec."Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the vehicle is armored.';
                }
                field("Invoice Number Armored"; Rec."Invoice Number Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the invoice number of the armored service.';
                }
                field("Amount Armored"; Rec."Amount Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the armored amount.';
                }
                field("Date Armored"; Rec."Date Armored")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the vehicle was armored.';
                }
            }

            group(Contract)
            {
                Caption = 'Contract';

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
                field("Period"; Rec."Period")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the period of the vehicle.';
                }
                field("Years"; Rec."Years")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of years.';
                }
                field("Devolution Date"; Rec."Devolution Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the vehicle was returned.';
                }
            }

            group(Values)
            {
                Caption = 'Values';

                field("Residual Value"; Rec."Residual Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the residual value of the vehicle.';
                }
                field("RV Provision"; Rec."RV Provision")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the residual value provision.';
                }
                field("Sold Price"; Rec."Sold Price")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the selling price of the vehicle.';
                }
                field("Profit/Loss"; Rec."Profit/Loss")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the profit or loss amount.';
                }
            }

            group(StatusDates)
            {
                Caption = 'Kinto - Status Dates';

                field("Available Vehicles Date"; Rec."Available Vehicles Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Available Vehicles.';
                }
                field("Active Date"; Rec."Active Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Active.';
                }
                field("Cancelled Date"; Rec."Cancelled Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Cancelled.';
                }
                field("Sold Date"; Rec."Sold Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Sold.';
                }
                field("Stolen Date"; Rec."Stolen Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Stolen.';
                }
                field("Total Loss Date"; Rec."Total Loss Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Total Loss.';
                }
                field("Loss Salvado Date"; Rec."Loss Salvado Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date the vehicle status was Total Loss/Salvado.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadIntoFixedAsset)
            {
                ApplicationArea = All;
                Caption = 'Load into Fixed Asset';
                ToolTip = 'Sends the contract and the vehicle data to the fixed asset linked to this vehicle.';
                Image = SendTo;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Rec.LoadIntoFixedAsset();
                    CurrPage.Update(false);
                    Message(LoadedIntoFixedAssetMsg, Rec."FA No.");
                end;
            }
            action(LinkFixedAsset)
            {
                ApplicationArea = All;
                Caption = 'Create Fixed Asset';
                ToolTip = 'Creates a fixed asset from this vehicle and links it back to the vehicle.';
                Image = New;

                trigger OnAction()
                begin
                    Rec.LinkToNewFixedAsset();
                    CurrPage.Update(false);
                    Message(LinkedToNewFixedAssetMsg, Rec."FA No.");
                end;
            }
        }
    }

    var
        LoadedIntoFixedAssetMsg: Label 'The contract and the vehicle data have been sent to fixed asset %1.', Comment = '%1 = fixed asset no.';
        LinkedToNewFixedAssetMsg: Label 'Fixed asset %1 has been created and linked to this vehicle.', Comment = '%1 = fixed asset no.';
}
