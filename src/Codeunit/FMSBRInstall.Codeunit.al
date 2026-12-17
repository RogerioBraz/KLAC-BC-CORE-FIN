codeunit 62201 "FMSBR Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        EnsureSetup();
    end;

    /// Garante o registro de Setup e as séries de numeração.
    /// Chamado pela instalação E pelo upgrade (o OnInstallAppPerCompany
    /// não roda quando só se publica uma versão nova, então sem isso o
    /// Setup nunca nasce em quem já tinha o app instalado).
    procedure EnsureSetup()
    var
        Setup: Record "FMSBR Kinto Setup";
    begin
        CreateNoSeries('FMSBR-CONTR', 'Contract Nos.', 'CT-00001', 'CT-99999');
        CreateNoSeries('FMSBR-VEH', 'Vehicle Nos.', 'VE-00001', 'VE-99999');

        if not Setup.Get() then begin
            Setup.Init();
            Setup."Contract Nos." := 'FMSBR-CONTR';
            Setup."Vehicle Nos." := 'FMSBR-VEH';
            Setup.Insert();
            exit;
        end;

        // Registro existe mas com a série vazia: preenche o que faltar,
        // sem sobrescrever o que o usuário já tenha escolhido.
        if Setup."Contract Nos." = '' then begin
            Setup."Contract Nos." := 'FMSBR-CONTR';
            Setup.Modify();
        end;
        if Setup."Vehicle Nos." = '' then begin
            Setup."Vehicle Nos." := 'FMSBR-VEH';
            Setup.Modify();
        end;
    end;

    local procedure CreateNoSeries(Code: Code[20]; Description: Text[100]; StartNo: Code[20]; EndNo: Code[20])
    var
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        if not NoSeries.Get(Code) then begin
            NoSeries.Init();
            NoSeries.Code := Code;
            NoSeries.Description := Description;
            NoSeries."Default Nos." := true;
            NoSeries."Manual Nos." := true;
            NoSeries.Insert(true);
        end;

        NoSeriesLine.SetRange("Series Code", Code);
        if NoSeriesLine.IsEmpty then begin
            NoSeriesLine.Init();
            NoSeriesLine."Series Code" := Code;
            NoSeriesLine."Line No." := 10000;
            NoSeriesLine."Starting No." := StartNo;
            NoSeriesLine."Ending No." := EndNo;
            NoSeriesLine."Increment-by No." := 1;
            NoSeriesLine.Insert(true);
        end;
    end;
}
