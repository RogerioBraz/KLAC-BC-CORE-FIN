page 62210 "FMSBR 2E Import Buffer"
{
    Caption = '2E Import Buffer';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "FMSBR 2E Import Buffer";
    Editable = false;
    DeleteAllowed = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Import No."; Rec."Import No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the import batch number.';
                }
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line number inside the batch.';
                }
                field("Excel Row No."; Rec."Excel Row No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the row number in the Excel file.';
                }
                field("2E Contract Code"; Rec."2E Contract Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract code from the 2E system.';
                }
                field("2E Item No."; Rec."2E Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item number from the 2E system.';
                }
                field("2E Customer Name"; Rec."2E Customer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer name from the 2E system.';
                }
                field("2E Plate"; Rec."2E Plate")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vehicle plate from the 2E system.';
                }
                field("2E Chassi"; Rec."2E Chassi")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the chassi from the 2E system.';
                }
                field("2E Model"; Rec."2E Model")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vehicle model from the 2E system.';
                }
                field("2E Monthly Value"; Rec."2E Monthly Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the monthly value from the 2E system.';
                }
                field("2E Status"; Rec."2E Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract status in the 2E system.';
                }
                field("2E Contract Opening Date"; Rec."2E Contract Opening Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract opening date.';
                }
                field("2E Contract End Date"; Rec."2E Contract End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract end date.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the import status of the line.';
                }
                field("Contract No."; Rec."Contract No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the contract created from this line.';
                }
                field("Vehicle No."; Rec."Vehicle No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vehicle created from this line.';
                }
                // O motivo da falha tem de ficar visivel na lista: antes so
                // aparecia linha a linha pela acao Show Error.
                field("Error Message"; Rec."Error Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies why the line could not be processed.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportFile)
            {
                ApplicationArea = All;
                Caption = 'Import 2E File';
                ToolTip = 'Imports the spreadsheet exported from the 2E system into this buffer.';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    ImportMgt: Codeunit "FMSBR 2E Import Mgt";
                    ImportNo: Integer;
                    LineCount: Integer;
                begin
                    ImportNo := ImportMgt.ImportInteractive();
                    if ImportNo = 0 then
                        exit;

                    LineCount := ImportMgt.ImportLineCount(ImportNo);
                    Message(ImportedMsg, ImportNo, LineCount);
                    CurrPage.Update(false);
                end;
            }
            action(Synchronize)
            {
                ApplicationArea = All;
                Caption = 'Create / Update Contracts and Vehicles';
                ToolTip = 'Creates what is missing and updates what already exists: contracts, vehicles, customers and the link to the fixed assets. Safe to run more than once.';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                begin
                    if Rec."Import No." = 0 then
                        exit;

                    if not Confirm(SyncQst, false, Rec."Import No.") then
                        exit;

                    ToMaster.Synchronize(Rec."Import No.");
                    Message(ToMaster.GetLastResultText());
                    CurrPage.Update(false);
                end;
            }
            action(SyncLedgerLinks)
            {
                ApplicationArea = All;
                Caption = 'Update Fixed Asset Entries';
                ToolTip = 'Checks the fixed assets for ledger entries and writes the contract, vehicle and customer of the asset into those entries. Needed for the asset values summed by contract.';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                begin
                    if Rec."Import No." = 0 then
                        exit;

                    if not Confirm(SyncEntriesQst, false, Rec."Import No.") then
                        exit;

                    ToMaster.SyncLedgerLinks(Rec."Import No.");
                    Message(ToMaster.GetLastResultText());
                    CurrPage.Update(false);
                end;
            }
            action(ShowErrors)
            {
                ApplicationArea = All;
                Caption = 'Show Error';
                ToolTip = 'Shows the error message of the selected line.';
                Image = Info;

                trigger OnAction()
                begin
                    if Rec."Error Message" = '' then
                        Message(NoErrorMsg)
                    else
                        Message(Rec."Error Message");
                end;
            }
        }
    }

    var
        ImportedMsg: Label 'Import batch %1 created with %2 line(s).', Comment = '%1 = import no., %2 = line count';
        NoErrorMsg: Label 'This line has no error.';
        SyncEntriesQst: Label 'Check the fixed assets of import batch %1 for ledger entries and update the contract, vehicle and customer on them?', Comment = '%1 = import no.';
        SyncQst: Label 'Create and update the contracts, vehicles, customers and fixed asset links of import batch %1?', Comment = '%1 = import no.';
}
