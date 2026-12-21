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
                field("FMSBR Contract No."; Rec."FMSBR Contract No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract linked to this fixed asset.';
                    Editable = false;
                }
                field("FMSBR Vehicle No."; Rec."FMSBR Vehicle No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vehicle linked to this fixed asset.';
                    Editable = false;
                }
                field("FMSBR Customer No."; Rec."FMSBR Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer of the contract linked to this fixed asset.';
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

    actions
    {
        addlast(Processing)
        {
            action(FMSBR_CreateVehicle)
            {
                ApplicationArea = All;
                Caption = 'Create Vehicle';
                ToolTip = 'Creates a vehicle from this fixed asset and links the two records.';
                Image = New;

                trigger OnAction()
                var
                    Vehicle: Record "FMSBR Vehicle";
                begin
                    if not Vehicle.CreateFromFixedAsset(Rec."No.") then begin
                        Message(FMSBR_VehicleAlreadyOrInvalidMsg);
                        exit;
                    end;

                    Rec.Validate("FMSBR Vehicle No.", Vehicle."No.");
                    Rec.Modify(true);
                    CurrPage.Update(false);
                    Message(FMSBR_VehicleCreatedMsg, Vehicle."No.");
                end;
            }
        }
    }

    var
        FMSBR_VehicleCreatedMsg: Label 'Vehicle %1 has been created and linked to this fixed asset.', Comment = '%1 = vehicle no.';
        FMSBR_VehicleAlreadyOrInvalidMsg: Label 'It was not possible to create the vehicle. Check that the fixed asset is saved and valid.';
}
