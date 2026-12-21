page 62201 "FMSBR Contract Card"
{
    Caption = 'Contract Card';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    SourceTable = "FMSBR Contract";

    layout
    {
        area(Content)
        {
            // Igual ao Item: filtro no topo, valores calculados abaixo.
            group(Filters)
            {
                Caption = 'Filters';

                field("Depreciation Book Filter"; Rec."Depreciation Book Filter")
                {
                    ApplicationArea = All;
                    ToolTip = 'Limits the asset values of this contract to one depreciation book.';
                }
            }

            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract number.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the contract.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer related to the contract.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the customer, brought from the customer record.';
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the contract starts.';
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the contract ends.';
                }
            }

            group(AssetValues)
            {
                Caption = 'Asset Values';

                field("Vehicle Count"; Rec."Vehicle Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many vehicles belong to this contract.';
                }
                field("Asset Acquisition Cost"; Rec."Asset Acquisition Cost")
                {
                    ApplicationArea = All;
                    DrillDown = true;
                    ToolTip = 'Specifies the total acquisition cost of the assets of this contract.';
                }
                field("Asset Book Value"; Rec."Asset Book Value")
                {
                    ApplicationArea = All;
                    DrillDown = true;
                    ToolTip = 'Specifies the total book value of the assets of this contract.';
                }
            }

            part(Vehicles; "FMSBR Vehicle ListPart")
            {
                ApplicationArea = All;
                SubPageLink = "Contract No." = field("No.");
            }
        }
    }

}
