codeunit 62201 "FMSBR Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Setup: Record "FMSBR Kinto Setup";
    begin
        if not Setup.Get() then begin
            CreateNoSeries('FMSBR-CONTR', 'Contract Nos.', 'CT-00001', 'CT-99999');
            CreateNoSeries('FMSBR-VEH', 'Vehicle Nos.', 'VE-00001', 'VE-99999');

            Setup.Init();
            Setup."Contract Nos." := 'FMSBR-CONTR';
            Setup."Vehicle Nos." := 'FMSBR-VEH';
            Setup.Insert();
        end;
    end;

    local procedure CreateNoSeries(Code: Code[20]; Description: Text[100]; StartNo: Code[20]; EndNo: Code[20])
    var
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        if NoSeries.Get(Code) then
            exit;

        NoSeries.Init();
        NoSeries.Code := Code;
        NoSeries.Description := Description;
        NoSeries."Default Nos." := true;
        NoSeries."Manual Nos." := true;
        NoSeries.Insert(true);

        NoSeriesLine.Init();
        NoSeriesLine."Series Code" := Code;
        NoSeriesLine."Line No." := 10000;
        NoSeriesLine."Starting No." := StartNo;
        NoSeriesLine."Ending No." := EndNo;
        NoSeriesLine."Increment-by No." := 1;
        NoSeriesLine.Insert(true);
    end;
}
