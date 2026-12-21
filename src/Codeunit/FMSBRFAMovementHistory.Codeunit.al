codeunit 62000 "FMSBR FA Movement History"
{
    // Snapshots the FMSBR identification fields of the Fixed Asset onto every
    // new FA Ledger Entry, so each movement keeps a historical record of the
    // asset's data at the time it was posted.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"FA Insert Ledger Entry", 'OnBeforeInsertFA', '', false, false)]
    local procedure FMSBR_OnBeforeInsertFA(var FALedgerEntry: Record "FA Ledger Entry")
    var
        FixedAsset: Record "Fixed Asset";
    begin
        if FALedgerEntry."FA No." = '' then
            exit;

        if not FixedAsset.Get(FALedgerEntry."FA No.") then
            exit;

        FALedgerEntry."FMSBR Armored" := FixedAsset."FMSBR Armored";
        FALedgerEntry."FMSBR Model" := FixedAsset."FMSBR Model";
        FALedgerEntry."FMSBR Invoice Number" := FixedAsset."FMSBR Invoice Number";
        FALedgerEntry."FMSBR Chassi" := FixedAsset."FMSBR Chassi";
        FALedgerEntry."FMSBR Plate" := FixedAsset."FMSBR Plate";
        FALedgerEntry."FMSBR Vehicle User" := FixedAsset."FMSBR Vehicle User";
        FALedgerEntry."FMSBR Vehicle Status" := FixedAsset."FMSBR Vehicle Status";
        FALedgerEntry."FMSBR Period" := FixedAsset."FMSBR Period";
        FALedgerEntry."FMSBR Years" := FixedAsset."FMSBR Years";
        FALedgerEntry."FMSBR Amount Armored" := FixedAsset."FMSBR Amount Armored";
        FALedgerEntry."FMSBR Date Armored" := FixedAsset."FMSBR Date Armored";
        FALedgerEntry."FMSBR Invoice Number Armored" := FixedAsset."FMSBR Invoice Number Armored";
        // Contrato e veiculo do ativo vao para o lancamento: e por eles que o
        // Contrato soma o valor do ativo, como o Inventory do Item soma
        // Item Ledger Entry.
        FALedgerEntry."FMSBR Contract No." := FixedAsset."FMSBR Contract No.";
        FALedgerEntry."FMSBR Vehicle No." := FixedAsset."FMSBR Vehicle No.";
        FALedgerEntry."FMSBR Customer No." := FixedAsset."FMSBR Customer No.";
    end;
}
