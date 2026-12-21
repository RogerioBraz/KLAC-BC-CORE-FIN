page 62010 "FMSBR Kinto Headline"
{
    Caption = 'Kinto';
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "FMSBR Kinto Setup";

    layout
    {
        area(Content)
        {
            group(Headline)
            {
                Caption = 'Kinto';

                field("Contract Nos."; Rec."Contract Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the no. series used for contracts.';
                }
                field("Vehicle Nos."; Rec."Vehicle Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the no. series used for vehicles.';
                }
            }
        }
    }
}
