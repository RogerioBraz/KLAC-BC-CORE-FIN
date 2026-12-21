page 62011 "FMSBR Kinto Activities"
{
    Caption = 'Kinto Activities';
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "FMSBR Kinto Setup";

    layout
    {
        area(Content)
        {
            cuegroup(ContractCues)
            {
                Caption = 'Contracts';

                field("Cue Contracts All"; Rec."Cue Contracts All")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Contract: Record "FMSBR Contract";
                    begin
                        Page.Run(Page::"FMSBR Contracts", Contract);
                    end;
                }
            }

            cuegroup(VehicleCues)
            {
                Caption = 'Vehicles';

                field("Cue Vehicles Active"; Rec."Cue Vehicles Active")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Vehicle: Record "FMSBR Vehicle";
                    begin
                        Vehicle.SetRange("Vehicle Status", Vehicle."Vehicle Status"::Active);
                        Page.Run(Page::"FMSBR Vehicles", Vehicle);
                    end;
                }
                field("Cue Vehicles Available"; Rec."Cue Vehicles Available")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Vehicle: Record "FMSBR Vehicle";
                    begin
                        Vehicle.SetRange("Vehicle Status", Vehicle."Vehicle Status"::"Available Vehicles");
                        Page.Run(Page::"FMSBR Vehicles", Vehicle);
                    end;
                }
                field("Cue Vehicles All"; Rec."Cue Vehicles All")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Vehicle: Record "FMSBR Vehicle";
                    begin
                        Page.Run(Page::"FMSBR Vehicles", Vehicle);
                    end;
                }
            }
        }
    }
}
