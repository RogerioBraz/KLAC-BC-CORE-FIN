page 62012 "FMSBR Kinto Role Center"
{
    Caption = 'Kinto';
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(Headline; "FMSBR Kinto Headline")
            {
                ApplicationArea = All;
            }
            part(KintoActivities; "FMSBR Kinto Activities")
            {
                ApplicationArea = All;
            }
            part("User Tasks Activities"; "User Tasks Activities")
            {
                ApplicationArea = Suite;
            }
            part("Approvals Activities"; "Approvals Activities")
            {
                ApplicationArea = Suite;
            }
            part("Emails"; "Email Activities")
            {
                ApplicationArea = Suite;
            }
            systempart(MyNotes; MyNotes)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Sections)
        {
            group(Fleet)
            {
                Caption = 'Fleet';

                action(OpenVehicles)
                {
                    Caption = 'Vehicles';
                    ApplicationArea = All;
                    Image = ItemTracking;
                    RunObject = page "FMSBR Vehicles";
                }
                action(OpenContracts)
                {
                    Caption = 'Contracts';
                    ApplicationArea = All;
                    Image = Document;
                    RunObject = page "FMSBR Contracts";
                }
                action(OpenFixedAssets)
                {
                    Caption = 'Fixed Assets';
                    ApplicationArea = All;
                    Image = Account;
                    RunObject = page "Fixed Asset List";
                }
                action(OpenCustomers)
                {
                    Caption = 'Customers';
                    ApplicationArea = All;
                    Image = Customer;
                    RunObject = page "Customer List";
                }
            }

            group(Setup)
            {
                Caption = 'Setup';

                action(OpenKintoSetup)
                {
                    Caption = 'Kinto Setup';
                    ApplicationArea = All;
                    Image = Setup;
                    RunObject = page "FMSBR Kinto Setup";
                }
            }
        }

        area(Processing)
        {
            action(OpenImport)
            {
                Caption = '2E Import';
                ApplicationArea = All;
                Image = Import;
                RunObject = page "FMSBR 2E Import Buffer";
            }
        }

        area(Creation)
        {
            action(NewContract)
            {
                Caption = 'New Contract';
                ApplicationArea = All;
                Image = NewDocument;
                RunObject = page "FMSBR Contract Card";
                RunPageMode = Create;
            }
            action(NewVehicle)
            {
                Caption = 'New Vehicle';
                ApplicationArea = All;
                Image = NewItem;
                RunObject = page "FMSBR Vehicle Card";
                RunPageMode = Create;
            }
        }
    }
}
