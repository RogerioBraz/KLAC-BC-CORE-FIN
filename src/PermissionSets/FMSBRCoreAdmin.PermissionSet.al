permissionset 62200 "FMSBR Core Admin"
{
    Caption = 'FMSBR Core Admin';

    Assignable = true;

    Permissions = tabledata "FMSBR Kinto Setup" = RIMD,
                  tabledata "FMSBR Contract" = RIMD,
                  tabledata "FMSBR Vehicle" = RIMD,
                  tabledata "FMSBR 2E Import Buffer" = RIMD,
                  tabledata Customer = RIMD,
                  tabledata "Sales & Receivables Setup" = R,
                  codeunit "Temp Blob" = X,
                  codeunit "File Management" = X,
                  tabledata "Fixed Asset" = RIMD,
                  tabledata "FA Ledger Entry" = R,
                  codeunit "FMSBR Vehicle Mgt" = X,
                  codeunit "FMSBR Install" = X,
                  codeunit "FMSBR Upgrade" = X,
                  codeunit "FMSBR 2E Import Mgt" = X,
                  codeunit "FMSBR 2E Import to Master" = X,
                  page "FMSBR Kinto Setup" = X,
                  page "FMSBR Contracts" = X,
                  page "FMSBR Contract Card" = X,
                  page "FMSBR Vehicles" = X,
                  page "FMSBR Vehicle Card" = X,
                  page "FMSBR Vehicle ListPart" = X,
                  page "FMSBR 2E Import Buffer" = X,
                  page "FMSBR Kinto Role Center" = X,
                  page "FMSBR Kinto Activities" = X,
                  page "FMSBR Kinto Headline" = X,
                  page "Customer List" = X,
                  page "Fixed Asset Card" = X,
                  page "Fixed Asset List" = X,
                  page "FA Ledger Entries" = X;
}
