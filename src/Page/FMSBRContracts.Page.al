page 62200 "FMSBR Contracts"
{
    Caption = 'Contracts';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "FMSBR Contract";
    CardPageId = "FMSBR Contract Card";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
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
                    ToolTip = 'Specifies the name of the customer related to the contract.';
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the contract starts.';
                }
                field("Depreciation Book Filter"; Rec."Depreciation Book Filter")
                {
                    ApplicationArea = All;
                    ToolTip = 'Limits the asset values to one depreciation book. Leave it empty to consider every book.';
                }
                field("Vehicle Count"; Rec."Vehicle Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many vehicles belong to this contract.';
                }
                field("Asset Acquisition Cost"; Rec."Asset Acquisition Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total acquisition cost of the assets of this contract.';
                }
                field("Asset Book Value"; Rec."Asset Book Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total book value of the assets of this contract.';
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date the contract ends.';
                }
            }
        }
    }

}
