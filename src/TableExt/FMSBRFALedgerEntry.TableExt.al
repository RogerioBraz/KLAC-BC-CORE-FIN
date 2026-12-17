tableextension 62101 "FMSBR FA Ledger Entry" extends "FA Ledger Entry"
{
    fields
    {
        field(62000; "FMSBR Armored"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Armored';
        }
        field(62001; "FMSBR Model"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Model';
        }
        field(62002; "FMSBR Invoice Number"; Code[35])
        {
            Caption = 'Invoice Number';
            DataClassification = CustomerContent;
        }
        field(62003; "FMSBR Chassi"; Code[30])
        {
            DataClassification = CustomerContent;
            Caption = 'Chassi';
        }
        field(62004; "FMSBR Plate"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Plate';
        }

        field(62005; "FMSBR Vehicle User"; Text[150])
        {
            DataClassification = CustomerContent;
            Caption = 'Vehicle User';
        }
        field(62006; "FMSBR Vehicle Status"; enum "FMSBR Fixed Asset Status")
        {
            DataClassification = CustomerContent;
            Caption = 'Vehicle Status';
        }


        field(62007; "FMSBR Period"; integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Period';
        }
        field(62008; "FMSBR Years"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Years';
        }

        field(62030; "FMSBR Amount Armored"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Amount Armored';
        }
        field(62031; "FMSBR Date Armored"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Date Armored';
        }
        field(62032; "FMSBR Invoice Number Armored"; Code[35])
        {
            Caption = 'Invoice Number Armored';
            DataClassification = CustomerContent;
        }
    }
}
