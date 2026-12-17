codeunit 62202 "FMSBR Upgrade"
{
    Subtype = Upgrade;

    trigger OnUpgradePerCompany()
    var
        Install: Codeunit "FMSBR Install";
    begin
        Install.EnsureSetup();
    end;
}
