pageextension 62002 "FMSBR FA Ledger Entries Ext" extends "FA Ledger Entries"
{
    layout
    {
        addafter(Description)
        {
            field("FMSBR Contract No."; Rec."FMSBR Contract No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the contract that was active when this movement was posted.';
            }
            field("FMSBR Vehicle No."; Rec."FMSBR Vehicle No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the vehicle linked to the fixed asset when this movement was posted.';
            }
            field("FMSBR Customer No."; Rec."FMSBR Customer No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the customer of the contract when this movement was posted.';
            }
            field("FMSBR Vehicle Status"; Rec."FMSBR Vehicle Status")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the status of the vehicle at the time of this movement.';
            }
            field("FMSBR Plate"; Rec."FMSBR Plate")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the license plate of the fixed asset at the time of this movement.';
            }
            field("FMSBR Chassi"; Rec."FMSBR Chassi")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the chassi number of the fixed asset at the time of this movement.';
            }
            field("FMSBR Model"; Rec."FMSBR Model")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the model of the fixed asset at the time of this movement.';
            }
            field("FMSBR Invoice Number"; Rec."FMSBR Invoice Number")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the invoice number related to the fixed asset at the time of this movement.';
            }
            field("FMSBR Vehicle User"; Rec."FMSBR Vehicle User")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the user of the vehicle at the time of this movement.';
            }
            field("FMSBR Period"; Rec."FMSBR Period")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the period of the vehicle at the time of this movement.';
            }
            field("FMSBR Years"; Rec."FMSBR Years")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the number of years at the time of this movement.';
            }
            field("FMSBR Armored"; Rec."FMSBR Armored")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies if the fixed asset was armored at the time of this movement.';
            }
            field("FMSBR Invoice Number Armored"; Rec."FMSBR Invoice Number Armored")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the invoice number for the armored vehicle at the time of this movement.';
            }
            field("FMSBR Amount Armored"; Rec."FMSBR Amount Armored")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the armored amount at the time of this movement.';
            }
            field("FMSBR Date Armored"; Rec."FMSBR Date Armored")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the date the vehicle was armored at the time of this movement.';
            }
            field("FA Class Code"; Rec."FA Class Code")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the fixed asset class code at the time of this movement.';
            }
            field("FA Subclass Code"; Rec."FA Subclass Code")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the fixed asset subclass code at the time of this movement.';
            }
        }
    }
}
