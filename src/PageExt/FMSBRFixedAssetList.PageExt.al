pageextension 62001 "FMSBR Fixed Asset List Ext" extends "Fixed Asset List"
{
    layout
    {
        addafter("No.")
        {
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
            field("FMSBR Contract No."; Rec."FMSBR Contract No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the contract linked to this fixed asset.';
            }
            field("FMSBR Vehicle No."; Rec."FMSBR Vehicle No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the vehicle linked to this fixed asset.';
            }
            field("FMSBR Customer No."; Rec."FMSBR Customer No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the customer of the contract linked to this fixed asset.';
            }
            field("FMSBR Vehicle User"; Rec."FMSBR Vehicle User")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the user of the vehicle.';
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
            field("FMSBR Available Vehicles Date"; Rec."FMSBR Available Vehicles Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Available Vehicles.';
            }
            field("FMSBR Active Date"; Rec."FMSBR Active Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Active.';
            }
            field("FMSBR Cancelled Date"; Rec."FMSBR Cancelled Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Cancelled.';
            }
            field("FMSBR Sold Date"; Rec."FMSBR Sold Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Sold.';
            }
            field("FMSBR Stolen Date"; Rec."FMSBR Stolen Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Stolen.';
            }
            field("FMSBR Total Loss Date"; Rec."FMSBR Total Loss Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Total Loss.';
            }
            field("FMSBR Loss Salvado Date"; Rec."FMSBR Loss Salvado Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date the vehicle status was Total Loss/Salvado.';
            }
            field("FMSBR Comments"; Rec."FMSBR Comments")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies comments related to the fixed asset.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(FMSBR_DeleteAllFixedAssets)
            {
                ApplicationArea = All;
                Caption = 'Delete All Fixed Assets';
                ToolTip = 'Deletes all fixed assets currently shown in the list (respecting any filters applied).';
                Image = Delete;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                    DeletedCount: Integer;
                    SkippedCount: Integer;
                begin
                    FixedAsset.CopyFilters(Rec);
                    if not FixedAsset.FindSet() then
                        exit;

                    if not Confirm(FMSBR_DeleteAllQst, false) then
                        exit;

                    repeat
                        if FMSBR_TryDeleteFixedAsset(FixedAsset) then
                            DeletedCount += 1
                        else
                            SkippedCount += 1;
                    until FixedAsset.Next() = 0;

                    if SkippedCount = 0 then
                        Message(FMSBR_AllDeletedMsg, DeletedCount)
                    else
                        Message(FMSBR_PartiallyDeletedMsg, DeletedCount, SkippedCount);
                end;
            }
        }
    }

    var
        FMSBR_DeleteAllQst: Label 'Do you want to delete all the fixed assets shown in the list?';
        FMSBR_AllDeletedMsg: Label '%1 fixed asset(s) have been deleted.', Comment = '%1 = number of deleted fixed assets';
        FMSBR_PartiallyDeletedMsg: Label '%1 fixed asset(s) have been deleted. %2 could not be deleted, for example because they have ledger entries.', Comment = '%1 = number of deleted fixed assets, %2 = number of skipped fixed assets';

    [TryFunction]
    local procedure FMSBR_TryDeleteFixedAsset(var FixedAsset: Record "Fixed Asset")
    begin
        FixedAsset.Delete(true);
    end;
}
