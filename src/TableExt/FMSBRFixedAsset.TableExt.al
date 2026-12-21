TableExtension 62100 "FMSBR Fixed Asset" extends "Fixed Asset"
{
    Caption = 'Fixed Asset';
    fields
    {

        field(62000; "FMSBR Armored"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Armored';
        }
        field(62001; "FMSBR Model"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Model';
        }
        field(62002; "FMSBR Invoice Number"; Code[35])
        {
            Caption = 'Invoice Number';
            DataClassification = CustomerContent;
        }
        field(62003; "FMSBR Chassi"; Code[30])
        {
            DataClassification = CustomerContent;
            Caption = 'Chassi';
        }
        field(62004; "FMSBR Plate"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Plate';
            trigger OnValidate()
            begin
                NormalizePlate();
                ValidatePlate();
            end;
        }

        field(62005; "FMSBR Vehicle User"; Text[150])
        {
            DataClassification = CustomerContent;
            Caption = 'Vehicle User';
        }
        field(62006; "FMSBR Vehicle Status"; enum "FMSBR Fixed Asset Status")
        {
            DataClassification = CustomerContent;
            Caption = 'Vehicle Status';
        }


        field(62007; "FMSBR Period"; integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Period';
        }
        field(62008; "FMSBR Years"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Years';
        }
        field(62009; "FMSBR Available Vehicles Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Available Vehicles Date';
        }
        field(62010; "FMSBR Active Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Active Date';
        }
        field(62011; "FMSBR Cancelled Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Cancelled Date';
        }

        field(62013; "FMSBR Sold Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Sold Date';
        }
        field(62014; "FMSBR Stolen Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Stolen Date';
        }
        field(62015; "FMSBR Total Loss Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Total Loss Date';
        }
        field(62016; "FMSBR Loss Salvado Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Total Loss/Salvado Date';
        }

        field(62030; "FMSBR Amount Armored"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Amount Armored';
        }
        field(62031; "FMSBR Date Armored"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Date Armored';
        }
        field(62032; "FMSBR Invoice Number Armored"; Code[35])
        {
            Caption = 'Invoice Number Armored';
            DataClassification = CustomerContent;
        }

        field(62039; "FMSBR Profit/Loss"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Profit/Loss';
        }
        field(62040; "FMSBR RV Provision"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'RV Provision';
        }
        field(62041; "FMSBR Sold Price"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Sold Price';
        }

        field(62042; "FMSBR Residual Value"; decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Residual Value';
        }

        field(62043; "FMSBR Contract Start Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Contract Start Date';
        }
        field(62044; "FMSBR Contract End Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Contract End Date';
        }
        field(62045; "FMSBR Devolution Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Devolution Date';
        }
        field(62047; "FMSBR Comments"; Text[250])
        {
            DataClassification = CustomerContent;
            Caption = 'Comments';
        }
        field(62048; "FMSBR Contract No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Contract No.';
            TableRelation = "FMSBR Contract";
        }
        field(62050; "FMSBR Customer No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Customer No.';
            TableRelation = Customer;
        }
        field(62049; "FMSBR Vehicle No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Vehicle No.';
            TableRelation = "FMSBR Vehicle";
        }
    }

    trigger OnBeforeInsert()
    begin
        UpdateVehicleStatusDate("FMSBR Vehicle Status");
    end;

    trigger OnBeforeModify()
    begin
        if "FMSBR Vehicle Status" <> xRec."FMSBR Vehicle Status" then
            UpdateVehicleStatusDate("FMSBR Vehicle Status");
    end;

    var
        CountryMissingErr: Label 'Select the country before entering the license plate.';
        PlateTooLongErr: Label 'The plate %1 exceeds the maximum length of %2 characters for %3.', Comment = '%1=Plate, %2=MaxLength, %3=Country';
        InvalidPlateErr: Label 'The plate %1 does not match the pattern for %2. Expected format: %3.', Comment = '%1=Plate, %2=Country, %3=Format';

    local procedure NormalizePlate()
    begin
        // Remove hífen, ponto e espaço e converte para maiúsculas.
        "FMSBR Plate" := UpperCase(DelChr("FMSBR Plate", '=', '- .'));
    end;

    local procedure ValidatePlate()
    var
        CompanyInformation: Record "Company Information";
        Regex: Codeunit Regex;
        Pattern: Text;
        MaxLength: Integer;
        FormatDesc: Text;
    begin
        CompanyInformation.Get();
        if CompanyInformation."Country/Region Code" = '' then
            Error(CountryMissingErr);

        GetPlatePattern(CompanyInformation."Country/Region Code", Pattern, MaxLength, FormatDesc);

        if StrLen("FMSBR Plate") > MaxLength then
            Error(PlateTooLongErr, "FMSBR Plate", MaxLength, CompanyInformation."Country/Region Code");

        if not Regex.IsMatch("FMSBR Plate", Pattern) then
            Error(InvalidPlateErr, "FMSBR Plate", CompanyInformation."Country/Region Code", FormatDesc);
    end;

    procedure GetPlatePattern(SelectedCountry: code[10]; var Pattern: Text; var MaxLength: Integer; var FormatDesc: Text)
    begin
        case SelectedCountry of
            'BR':
                begin
                    Pattern := '^([A-Z]{3}[0-9][A-Z0-9][0-9]{2}|[A-Z]{3}[0-9]{4})$';
                    MaxLength := 7;
                    FormatDesc := 'ABC1D23 (Mercosul) ou ABC1234 (modelo antigo)';
                end;
            'AR':
                begin
                    Pattern := '^[A-Z]{2}[0-9]{3}[A-Z]{2}$';
                    MaxLength := 7;
                    FormatDesc := 'AB123CD';
                end;
            'UY':
                begin
                    Pattern := '^[A-Z]{3}[0-9]{4}$';
                    MaxLength := 7;
                    FormatDesc := 'ABC1234';
                end;
            'PY':
                begin
                    Pattern := '^([A-Z]{4}[0-9]{3}|[0-9]{3}[A-Z]{4})$';
                    MaxLength := 7;
                    FormatDesc := 'ABCD123 (carro) ou 123ABCD (moto)';
                end;
            'CL':
                begin
                    Pattern := '^[A-Z]{4}[0-9]{2}[0-9K]?$';
                    MaxLength := 7;
                    FormatDesc := 'ABCD12 + DV opcional (0-9 ou K, módulo 11)';
                end;
            'MX':
                begin
                    Pattern := '^[A-Z]{3}[0-9]{2}[A-KM-Z]$';
                    MaxLength := 7;
                    FormatDesc := 'ABC99D (sem a letra I; séries variam por estado)';
                end;
            'CO':
                begin
                    Pattern := '^([A-Z]{3}[0-9]{3}|[A-Z]{3}[0-9]{2}[A-Z])$';
                    MaxLength := 6;
                    FormatDesc := 'ABC123 (carro) ou ABC12D (moto)';
                end;
            'PE':
                begin
                    Pattern := '^[A-Z]{3}[0-9]{3}$';
                    MaxLength := 6;
                    FormatDesc := 'ABC123 (1ª letra indica a categoria)';
                end;
            'EC':
                begin
                    Pattern := '^[A-Z]{3}[0-9]{3}$';
                    MaxLength := 6;
                    FormatDesc := 'ABC123 (1ª letra indica a província)';
                end;
            'VE':
                begin
                    Pattern := '^[A-Z]{2}[0-9]{3}[A-Z]{2}$';
                    MaxLength := 7;
                    FormatDesc := 'AB123CD (última letra = região)';
                end;
            'BO':
                begin
                    Pattern := '^[0-9]{4}[A-Z]{3}$';
                    MaxLength := 7;
                    FormatDesc := '1234ABC';
                end;
        end;
    end;

    local procedure UpdateVehicleStatusDate(VehicleStatus: Enum "FMSBR Fixed Asset Status")
    begin
        case VehicleStatus of
            VehicleStatus::"Available Vehicles":
                "FMSBR Available Vehicles Date" := Today();
            VehicleStatus::Active:
                "FMSBR Active Date" := Today();
            VehicleStatus::Cancelled:
                "FMSBR Cancelled Date" := Today();
            VehicleStatus::Sold:
                "FMSBR Sold Date" := Today();
            VehicleStatus::Stolen:
                "FMSBR Stolen Date" := Today();
            VehicleStatus::"Total Loss":
                "FMSBR Total Loss Date" := Today();
            VehicleStatus::"Total Loss/Salvado":
                "FMSBR Loss Salvado Date" := Today();
        end;
    end;

}
