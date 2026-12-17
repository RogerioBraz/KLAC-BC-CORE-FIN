permissionset 62200 "FMSBR Core Admin"
{
    Caption = 'FMSBR Core Admin';

    Assignable = true;

    Permissions = tabledata "FMSBR Kinto Setup" = RIMD,
                  tabledata "FMSBR Contract" = RIMD,
                  tabledata "FMSBR Vehicle" = RIMD,
                  tabledata "Fixed Asset" = RIMD,
                  tabledata "FA Ledger Entry" = R,
                  codeunit "FMSBR Vehicle Mgt" = X,
                  codeunit "FMSBR Install" = X,
                  codeunit "FMSBR Upgrade" = X,
                  page "FMSBR Kinto Setup" = X,
                  page "FMSBR Contracts" = X,
                  page "FMSBR Contract Card" = X,
                  page "FMSBR Vehicles" = X,
                  page "FMSBR Vehicle Card" = X,
                  page "FMSBR Vehicle ListPart" = X,
                  page "Fixed Asset Card" = X,
                  page "Fixed Asset List" = X,
                  page "FA Ledger Entries" = X;
}
