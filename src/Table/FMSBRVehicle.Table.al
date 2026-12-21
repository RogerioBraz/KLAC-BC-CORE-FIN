table 62202 "FMSBR Vehicle"
{
    Caption = 'Vehicle';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
        }
        field(5; "Contract No."; Code[20])
        {
            Caption = 'Contract No.';
            DataClassification = CustomerContent;
            TableRelation = "FMSBR Contract";

            trigger OnValidate()
            begin
                UpdateFromContract();
            end;
        }
        field(6; "Contract Description"; Text[100])
        {
            Caption = 'Contract Description';
            FieldClass = FlowField;
            CalcFormula = lookup("FMSBR Contract".Description where("No." = field("Contract No.")));
        }
        field(10; "FA No."; Code[20])
        {
            Caption = 'FA No.';
            DataClassification = CustomerContent;
            TableRelation = "Fixed Asset";
        }
        field(20; "Plate"; Code[20])
        {
            Caption = 'Plate';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                VehicleMgt.NormalizeAndValidatePlate("Plate");
            end;
        }
        field(21; "Model"; Text[100])
        {
            Caption = 'Model';
            DataClassification = CustomerContent;
        }
        field(22; "Chassi"; Code[30])
        {
            Caption = 'Chassi';
            DataClassification = CustomerContent;
        }
        field(23; "Vehicle User"; Text[150])
        {
            Caption = 'Vehicle User';
            DataClassification = CustomerContent;
        }
        field(24; "Vehicle Status"; Enum "FMSBR Fixed Asset Status")
        {
            Caption = 'Vehicle Status';
            DataClassification = CustomerContent;
        }
        field(25; "Invoice Number"; Code[35])
        {
            Caption = 'Invoice Number';
            DataClassification = CustomerContent;
        }
        field(26; "Armored"; Boolean)
        {
            Caption = 'Armored';
            DataClassification = CustomerContent;
        }
        field(27; "Invoice Number Armored"; Code[35])
        {
            Caption = 'Invoice Number Armored';
            DataClassification = CustomerContent;
        }
        field(28; "Amount Armored"; Decimal)
        {
            Caption = 'Amount Armored';
            DataClassification = CustomerContent;
        }
        field(29; "Date Armored"; Date)
        {
            Caption = 'Date Armored';
            DataClassification = CustomerContent;
        }

        field(40; "Period"; Integer)
        {
            Caption = 'Period';
            DataClassification = CustomerContent;
        }
        field(41; "Years"; Integer)
        {
            Caption = 'Years';
            DataClassification = CustomerContent;
        }
        field(42; "Contract Start Date"; Date)
        {
            Caption = 'Contract Start Date';
            DataClassification = CustomerContent;
        }
        field(43; "Contract End Date"; Date)
        {
            Caption = 'Contract End Date';
            DataClassification = CustomerContent;
        }
        field(44; "Devolution Date"; Date)
        {
            Caption = 'Devolution Date';
            DataClassification = CustomerContent;
        }

        field(50; "Residual Value"; Decimal)
        {
            Caption = 'Residual Value';
            DataClassification = CustomerContent;
        }
        field(51; "RV Provision"; Decimal)
        {
            Caption = 'RV Provision';
            DataClassification = CustomerContent;
        }
        field(52; "Sold Price"; Decimal)
        {
            Caption = 'Sold Price';
            DataClassification = CustomerContent;
        }
        field(53; "Profit/Loss"; Decimal)
        {
            Caption = 'Profit/Loss';
            DataClassification = CustomerContent;
        }

        field(60; "Available Vehicles Date"; Date)
        {
            Caption = 'Available Vehicles Date';
            DataClassification = CustomerContent;
        }
        field(61; "Active Date"; Date)
        {
            Caption = 'Active Date';
            DataClassification = CustomerContent;
        }
        field(62; "Cancelled Date"; Date)
        {
            Caption = 'Cancelled Date';
            DataClassification = CustomerContent;
        }
        field(63; "Sold Date"; Date)
        {
            Caption = 'Sold Date';
            DataClassification = CustomerContent;
        }
        field(64; "Stolen Date"; Date)
        {
            Caption = 'Stolen Date';
            DataClassification = CustomerContent;
        }
        field(65; "Total Loss Date"; Date)
        {
            Caption = 'Total Loss Date';
            DataClassification = CustomerContent;
        }
        field(66; "Loss Salvado Date"; Date)
        {
            Caption = 'Total Loss/Salvado Date';
            DataClassification = CustomerContent;
        }

        field(70; "Comments"; Text[250])
        {
            Caption = 'Comments';
            DataClassification = CustomerContent;
        }

        // --- Dados de origem do sistema 2E (extrato Contrato Item Veiculo) ---
        field(100; "2E Contract Code"; Integer)
        {
            Caption = '2E Contract Code';
            DataClassification = CustomerContent;
        }
        field(101; "2E Item No."; Integer)
        {
            Caption = '2E Item';
            DataClassification = CustomerContent;
        }
        field(102; "2E Plate"; Code[20])
        {
            Caption = '2E Plate';
            DataClassification = CustomerContent;
        }
        field(103; "2E Chassi"; Code[30])
        {
            Caption = '2E Chassi';
            DataClassification = CustomerContent;
        }
        field(104; "2E Renavam"; Code[20])
        {
            Caption = '2E Renavam';
            DataClassification = CustomerContent;
        }
        field(105; "2E Monthly Value"; Decimal)
        {
            Caption = '2E Monthly Value';
            DataClassification = CustomerContent;
        }
        field(106; "2E Status"; Text[30])
        {
            Caption = '2E Status';
            DataClassification = CustomerContent;
        }
        field(107; "2E Make"; Text[50])
        {
            Caption = '2E Make';
            DataClassification = CustomerContent;
        }
        field(108; "2E Model"; Text[100])
        {
            Caption = '2E Model';
            DataClassification = CustomerContent;
        }
        field(109; "2E Color"; Text[50])
        {
            Caption = '2E Color';
            DataClassification = CustomerContent;
        }
        field(110; "2E Driver"; Text[150])
        {
            Caption = '2E Driver';
            DataClassification = CustomerContent;
        }
        field(111; "2E Driver Email"; Text[100])
        {
            Caption = '2E Driver Email';
            DataClassification = CustomerContent;
        }
        field(112; "2E VIP"; Boolean)
        {
            Caption = '2E VIP';
            DataClassification = CustomerContent;
        }
        field(113; "2E Tracker"; Boolean)
        {
            Caption = '2E Tracker';
            DataClassification = CustomerContent;
        }
        field(114; "2E Armored"; Boolean)
        {
            Caption = '2E Armored';
            DataClassification = CustomerContent;
        }
        field(115; "2E Insurance Spec"; Text[50])
        {
            Caption = '2E Insurance Spec';
            DataClassification = CustomerContent;
        }
        field(116; "2E Registration State"; Code[10])
        {
            Caption = '2E Registration State';
            DataClassification = CustomerContent;
        }
        field(117; "2E Vehicle Branch"; Text[100])
        {
            Caption = '2E Vehicle Branch';
            DataClassification = CustomerContent;
        }
        field(118; "2E Segment"; Text[50])
        {
            Caption = '2E Segment';
            DataClassification = CustomerContent;
        }
        field(119; "2E Adjustment Frequency"; Text[20])
        {
            Caption = '2E Adjustment Frequency';
            DataClassification = CustomerContent;
        }
        field(120; "2E Sales Channel"; Text[50])
        {
            Caption = '2E Sales Channel';
            DataClassification = CustomerContent;
        }
        field(121; "2E Renewal"; Boolean)
        {
            Caption = '2E Renewal';
            DataClassification = CustomerContent;
        }
        field(122; "2E Termination Type"; Text[30])
        {
            Caption = '2E Termination Type';
            DataClassification = CustomerContent;
        }
        field(123; "2E Return Checklist"; Text[10])
        {
            Caption = '2E Return Checklist';
            DataClassification = CustomerContent;
        }
        field(124; "2E Pickup Date"; Date)
        {
            Caption = '2E Pickup Date';
            DataClassification = CustomerContent;
        }
        field(125; "2E Yard Delivery Date"; Date)
        {
            Caption = '2E Yard Delivery Date';
            DataClassification = CustomerContent;
        }
        field(126; "2E Next Adjustment Date"; Date)
        {
            Caption = '2E Next Adjustment Date';
            DataClassification = CustomerContent;
        }
        field(127; "2E Return Date"; Date)
        {
            Caption = '2E Return Date';
            DataClassification = CustomerContent;
        }
        field(128; "2E Status Change At"; DateTime)
        {
            Caption = '2E Status Change At';
            DataClassification = CustomerContent;
        }
        field(129; "2E Previous Contract End Date"; Date)
        {
            Caption = '2E Previous Contract End Date';
            DataClassification = CustomerContent;
        }
        field(130; "2E Current Contract End Date"; Date)
        {
            Caption = '2E Current Contract End Date';
            DataClassification = CustomerContent;
        }
        field(131; "2E Customer Group"; Text[100])
        {
            Caption = '2E Customer Group';
            DataClassification = CustomerContent;
        }
        field(132; "2E Main CNPJ"; Text[20])
        {
            Caption = '2E Main CNPJ';
            DataClassification = CustomerContent;
        }
        field(133; "2E Branch CNPJ"; Text[20])
        {
            Caption = '2E Branch CNPJ';
            DataClassification = CustomerContent;
        }
        field(134; "2E Prospect Document"; Text[20])
        {
            Caption = '2E Prospect Document';
            DataClassification = CustomerContent;
        }

        // --- Valor do ativo ---
        // O livro e FlowFilter e os valores sao NORMAL, calculados em
        // CalcAssetValue a partir do filtro. FlowField nao pode ser a fonte de
        // outro FlowField (o Contrato soma estes campos), e lookups que
        // dependem de FlowFilter estouram ao abrir a pagina:
        // "A flow field is part of the query column list".
        field(140; "Depreciation Book Filter"; Code[20])
        {
            Caption = 'Depreciation Book Filter';
            FieldClass = FlowFilter;
            TableRelation = "Depreciation Book";
            ToolTip = 'Limits the asset value below to one depreciation book. Leave it empty to use the first book of the asset.';
        }
        field(141; "Asset Acquisition Cost"; Decimal)
        {
            Caption = 'Asset Acquisition Cost';
            AutoFormatType = 1;
            DataClassification = CustomerContent;
        }
        field(142; "Asset Book Value"; Decimal)
        {
            Caption = 'Asset Book Value';
            AutoFormatType = 1;
            DataClassification = CustomerContent;
        }
        field(143; "Asset Value Date"; Date)
        {
            Caption = 'Asset Value Date';
            DataClassification = CustomerContent;
        }
        field(144; "Asset Value Source"; Text[100])
        {
            Caption = 'Asset Value Source';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Contract; "Contract No.", "No.")
        {
        }
        key(Plate; "Plate")
        {
        }
        key("2E Plate"; "2E Plate")
        {
        }
        key("2E Contract Code"; "2E Contract Code")
        {
        }
    }

    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := GetNextNo();

        if "Vehicle Status" = "Vehicle Status"::" " then
            "Vehicle Status" := "Vehicle Status"::"Available Vehicles";

        UpdateFromContract();
        UpdateVehicleStatusDate("Vehicle Status");
    end;

    trigger OnModify()
    begin
        if "Vehicle Status" <> xRec."Vehicle Status" then
            UpdateVehicleStatusDate("Vehicle Status");
    end;

    /// Le o valor do livro de depreciacao do ativo, respeitando o FlowFilter.
    /// Chamado pelas paginas (OnAfterGetRecord), nao e FlowField: um FlowField
    /// que dependa de FlowFilter e que alimente outro FlowField estoura a
    /// pagina com "A flow field is part of the query column list".
    procedure CalcAssetValue()
    var
        FADeprBook: Record "FA Depreciation Book";
        BookCode: Code[20];
        FANo: Code[20];
    begin
        Clear("Asset Acquisition Cost");
        Clear("Asset Book Value");
        Clear("Asset Value Date");
        Clear("Asset Value Source");

        FANo := "FA No.";
        if FANo = '' then
            // Veiculo ainda sem vinculo: procura o ativo pela placa/chassi,
            // senao o valor nunca aparece antes de rodar a vinculacao.
            FANo := FindFixedAssetNoByPlateOrChassi();

        if FANo = '' then begin
            "Asset Value Source" := NoAssetFoundTxt;
            exit;
        end;

        BookCode := GetAssetBookCode(FANo);
        if BookCode = '' then begin
            "Asset Value Source" := StrSubstNo(NoBookFoundTxt, FANo);
            exit;
        end;

        if not FADeprBook.Get(FANo, BookCode) then begin
            "Asset Value Source" := StrSubstNo(BookNotInAssetTxt, BookCode, FANo);
            exit;
        end;

        "Asset Acquisition Cost" := FADeprBook."Acquisition Cost";
        "Asset Book Value" := FADeprBook."Book Value";
        "Asset Value Date" := FADeprBook."Last Depreciation Date";
        LastAssetBookCode := BookCode;
        LastFixedAssetNo := FANo;
        "Asset Value Source" := StrSubstNo(SourceTxt, FANo, BookCode);
    end;

    /// Ativo que casa com a placa ou o chassi deste veiculo.
    local procedure FindFixedAssetNoByPlateOrChassi(): Code[20]
    var
        FixedAsset: Record "Fixed Asset";
    begin
        if "Plate" <> '' then begin
            FixedAsset.SetRange("FMSBR Plate", "Plate");
            FixedAsset.SetLoadFields("No.");
            if FixedAsset.FindFirst() then
                exit(FixedAsset."No.");
        end;

        FixedAsset.Reset();
        if "Chassi" <> '' then begin
            FixedAsset.SetRange("FMSBR Chassi", "Chassi");
            FixedAsset.SetLoadFields("No.");
            if FixedAsset.FindFirst() then
                exit(FixedAsset."No.");
        end;

        exit('');
    end;

    /// Codigo do livro: o do filtro quando informado, senao o primeiro livro
    /// do ativo em ordem de codigo (deterministico).
    procedure GetAssetBookCode(FANo: Code[20]): Code[20]
    var
        FADeprBook: Record "FA Depreciation Book";
        BookFilter: Text;
    begin
        BookFilter := GetFilter("Depreciation Book Filter");
        if BookFilter <> '' then
            exit(CopyStr(BookFilter, 1, 20));

        FADeprBook.SetRange("FA No.", FANo);
        FADeprBook.SetLoadFields("Depreciation Book Code");
        if FADeprBook.FindFirst() then
            exit(FADeprBook."Depreciation Book Code");

        exit('');
    end;

    procedure GetLastAssetBookCode(): Code[20]
    begin
        exit(LastAssetBookCode);
    end;

    procedure GetLastFixedAssetNo(): Code[20]
    begin
        exit(LastFixedAssetNo);
    end;

    procedure UpdateFromContract()
    var
        Contract: Record "FMSBR Contract";
    begin
        if "Contract No." = '' then
            exit;

        if Contract.Get("Contract No.") then begin
            "Contract Start Date" := Contract."Start Date";
            "Contract End Date" := Contract."End Date";
        end;
    end;

    procedure LoadIntoFixedAsset()
    var
        FixedAsset: Record "Fixed Asset";
    begin
        if "FA No." = '' then
            Error(NoFixedAssetLinkedErr, "No.");

        if not FixedAsset.Get("FA No.") then
            Error(FixedAssetNotFoundErr, "FA No.");

        LoadIntoFixedAsset(FixedAsset);
    end;

    procedure LoadIntoFixedAsset(var FixedAsset: Record "Fixed Asset")
    begin
        FixedAsset.Validate("FMSBR Contract No.", "Contract No.");
        FixedAsset.Validate("FMSBR Vehicle No.", "No.");
        FixedAsset.Validate("FMSBR Plate", "Plate");
        FixedAsset.Validate("FMSBR Model", "Model");
        FixedAsset.Validate("FMSBR Chassi", "Chassi");
        FixedAsset.Validate("FMSBR Vehicle User", "Vehicle User");
        FixedAsset.Validate("FMSBR Vehicle Status", "Vehicle Status");
        FixedAsset.Validate("FMSBR Invoice Number", "Invoice Number");
        FixedAsset.Validate("FMSBR Armored", "Armored");
        FixedAsset.Validate("FMSBR Invoice Number Armored", "Invoice Number Armored");
        FixedAsset.Validate("FMSBR Amount Armored", "Amount Armored");
        FixedAsset.Validate("FMSBR Date Armored", "Date Armored");
        FixedAsset.Validate("FMSBR Period", "Period");
        FixedAsset.Validate("FMSBR Years", "Years");
        FixedAsset.Validate("FMSBR Residual Value", "Residual Value");
        FixedAsset.Validate("FMSBR RV Provision", "RV Provision");
        FixedAsset.Validate("FMSBR Sold Price", "Sold Price");
        FixedAsset.Validate("FMSBR Profit/Loss", "Profit/Loss");
        FixedAsset.Validate("FMSBR Contract Start Date", "Contract Start Date");
        FixedAsset.Validate("FMSBR Contract End Date", "Contract End Date");
        FixedAsset.Validate("FMSBR Devolution Date", "Devolution Date");
        FixedAsset.Validate("FMSBR Comments", "Comments");
        FixedAsset.Modify(true);
    end;

    procedure LinkToNewFixedAsset()
    var
        FixedAsset: Record "Fixed Asset";
    begin
        if "FA No." <> '' then
            Error(FixedAssetAlreadyLinkedErr, "FA No.");

        FixedAsset.Init();
        FixedAsset.Insert(true);

        "FA No." := FixedAsset."No.";
        Modify(true);

        LoadIntoFixedAsset(FixedAsset);
    end;

    procedure CreateFromFixedAsset(FixedAssetNo: Code[20]): Boolean
    var
        FixedAsset: Record "Fixed Asset";
    begin
        if FixedAssetNo = '' then
            exit(false);

        if not FixedAsset.Get(FixedAssetNo) then
            exit(false);

        Init();
        "FA No." := FixedAssetNo;
        "Plate" := FixedAsset."FMSBR Plate";
        "Model" := FixedAsset."FMSBR Model";
        "Chassi" := FixedAsset."FMSBR Chassi";
        "Vehicle User" := FixedAsset."FMSBR Vehicle User";
        "Vehicle Status" := FixedAsset."FMSBR Vehicle Status";
        "Invoice Number" := FixedAsset."FMSBR Invoice Number";
        "Armored" := FixedAsset."FMSBR Armored";
        "Invoice Number Armored" := FixedAsset."FMSBR Invoice Number Armored";
        "Amount Armored" := FixedAsset."FMSBR Amount Armored";
        "Date Armored" := FixedAsset."FMSBR Date Armored";
        "Period" := FixedAsset."FMSBR Period";
        "Years" := FixedAsset."FMSBR Years";
        "Residual Value" := FixedAsset."FMSBR Residual Value";
        "RV Provision" := FixedAsset."FMSBR RV Provision";
        "Sold Price" := FixedAsset."FMSBR Sold Price";
        "Profit/Loss" := FixedAsset."FMSBR Profit/Loss";
        "Comments" := FixedAsset."FMSBR Comments";
        Insert(true);

        exit(true);
    end;

    local procedure GetNextNo(): Code[20]
    begin
        if not Setup.Get() then
            Error(SetupMissingErr);

        exit(Setup.GetNextVehicleNo());
    end;

    local procedure UpdateVehicleStatusDate(VehicleStatus: Enum "FMSBR Fixed Asset Status")
    begin
        case VehicleStatus of
            VehicleStatus::"Available Vehicles":
                "Available Vehicles Date" := Today();
            VehicleStatus::Active:
                "Active Date" := Today();
            VehicleStatus::Cancelled:
                "Cancelled Date" := Today();
            VehicleStatus::Sold:
                "Sold Date" := Today();
            VehicleStatus::Stolen:
                "Stolen Date" := Today();
            VehicleStatus::"Total Loss":
                "Total Loss Date" := Today();
            VehicleStatus::"Total Loss/Salvado":
                "Loss Salvado Date" := Today();
        end;
    end;

    var
        Setup: Record "FMSBR Kinto Setup";
        NoAssetFoundTxt: Label 'No fixed asset found for this plate or chassi.';
        NoBookFoundTxt: Label 'Fixed asset %1 has no depreciation book.', Comment = '%1 = fixed asset no.';
        BookNotInAssetTxt: Label 'Book %1 is not set up for fixed asset %2.', Comment = '%1 = book code, %2 = fixed asset no.';
        SourceTxt: Label 'Asset %1 / book %2', Comment = '%1 = fixed asset no., %2 = depreciation book';
        LastAssetBookCode: Code[20];
        LastFixedAssetNo: Code[20];
        VehicleMgt: Codeunit "FMSBR Vehicle Mgt";
        SetupMissingErr: Label 'The Kinto Setup has not been configured.';
        VehicleNosMissingErr: Label 'The Vehicle Nos. series is not configured in the Kinto Setup.';
        NoFixedAssetLinkedErr: Label 'Vehicle %1 has no fixed asset linked. Use Create Fixed Asset first or enter the FA No.', Comment = '%1 = vehicle no.';
        FixedAssetNotFoundErr: Label 'The fixed asset %1 does not exist.', Comment = '%1 = fixed asset no.';
        FixedAssetAlreadyLinkedErr: Label 'This vehicle is already linked to fixed asset %1.', Comment = '%1 = fixed asset no.';
}
