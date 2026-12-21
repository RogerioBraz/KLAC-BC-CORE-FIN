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
            action(ProcessImport)
            {
                ApplicationArea = All;
                Caption = 'Create Contracts and Vehicles';
                ToolTip = 'Creates the contracts and vehicles from the selected import batch.';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                    ImportNo: Integer;
                    Processed: Integer;
                begin
                    ImportNo := Rec."Import No.";
                    if ImportNo = 0 then
                        exit;

                    if not Confirm(ProcessQst, false, ImportNo) then
                        exit;

                    Processed := ToMaster.ProcessImport(ImportNo);
                    Message(ToMaster.GetLastResultText());
                    if Processed = 0 then
                        Message(NothingProcessedMsg);
                    CurrPage.Update(false);
                end;
            }
            action(CreateCustomers)
            {
                ApplicationArea = All;
                Caption = 'Create Customers';
                ToolTip = 'Creates in Business Central the customers of the 2E that do not exist yet, using the standard customer number series.';
                Image = Customer;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                    Created: Integer;
                begin
                    if Rec."Import No." = 0 then
                        exit;

                    if not Confirm(CreateCustomersQst, false, Rec."Import No.") then
                        exit;

                    Created := ToMaster.CreateMissingCustomers(Rec."Import No.");
                    Message(CustomersCreatedMsg, Created);
                    CurrPage.Update(false);
                end;
            }
            action(UpdateContractsVehicles)
            {
                ApplicationArea = All;
                Caption = 'Update Contracts and Vehicles';
                ToolTip = 'Refreshes the existing contracts and vehicles with the current data of the selected import batch.';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                    Updated: Integer;
                begin
                    if Rec."Import No." = 0 then
                        exit;

                    if not Confirm(UpdateQst, false, Rec."Import No.") then
                        exit;

                    Updated := ToMaster.UpdateContractsAndVehicles(Rec."Import No.");
                    Message(ToMaster.GetLastResultText());
                    CurrPage.Update(false);
                end;
            }
            action(LinkFixedAssets)
            {
                ApplicationArea = All;
                Caption = 'Link Fixed Assets';
                ToolTip = 'Finds the fixed asset by plate or chassi and writes the contract and vehicle numbers on it.';
                Image = LinkAccount;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ToMaster: Codeunit "FMSBR 2E Import to Master";
                    Linked: Integer;
                begin
                    if Rec."Import No." = 0 then
                        exit;

                    if not Confirm(LinkQst, false, Rec."Import No.") then
                        exit;

                    Linked := ToMaster.LinkFixedAssets(Rec."Import No.");
                    Message(LinkedMsg, Linked);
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
        CreateCustomersQst: Label 'Create the customers of import batch %1 that do not exist in Business Central?', Comment = '%1 = import no.';
        CustomersCreatedMsg: Label '%1 customer(s) created.', Comment = '%1 = created count';
        UpdateQst: Label 'Update the contracts and vehicles with the data of import batch %1?', Comment = '%1 = import no.';
        UpdatedMsg: Label '%1 vehicle(s) updated.', Comment = '%1 = updated count';
        LinkQst: Label 'Find the fixed assets by plate or chassi and link them to the contracts of batch %1?', Comment = '%1 = import no.';
        LinkedMsg: Label '%1 fixed asset(s) linked to contracts.', Comment = '%1 = linked count';
        ProcessQst: Label 'Create the contracts and vehicles from import batch %1?', Comment = '%1 = import no.';
        NothingProcessedMsg: Label 'No line was created. Check the Error Message column: use Show Error on a line with Status = Invalid to read the reason.';
        ProcessedMsg: Label 'Import batch %1: %2 line(s) processed.', Comment = '%1 = import no., %2 = processed count';
}
