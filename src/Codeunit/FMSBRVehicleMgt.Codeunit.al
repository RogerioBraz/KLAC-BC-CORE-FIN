codeunit 62200 "FMSBR Vehicle Mgt"
{
    // Shared vehicle business rules. Kept in one place so the plate pattern
    // table (per country) is not duplicated between the Fixed Asset and the
    // Vehicle tables.

    /// Normaliza sem validar. A importacao usa esta versao: uma placa fora
    /// do padrao nao pode derrubar o lote inteiro.
    procedure NormalizePlateOnly(var Plate: Code[20])
    begin
        NormalizePlate(Plate);
    end;

    procedure NormalizeAndValidatePlate(var Plate: Code[20])
    begin
        NormalizePlate(Plate);
        ValidatePlate(Plate);
    end;

    local procedure NormalizePlate(var Plate: Code[20])
    begin
        // Remove hífen, ponto e espaço e converte para maiúsculas.
        Plate := UpperCase(DelChr(Plate, '=', '- .'));
    end;

    local procedure ValidatePlate(Plate: Code[20])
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

        if StrLen(Plate) > MaxLength then
            Error(PlateTooLongErr, Plate, MaxLength, CompanyInformation."Country/Region Code");

        if not Regex.IsMatch(Plate, Pattern) then
            Error(InvalidPlateErr, Plate, CompanyInformation."Country/Region Code", FormatDesc);
    end;

    procedure GetPlatePattern(SelectedCountry: Code[10]; var Pattern: Text; var MaxLength: Integer; var FormatDesc: Text)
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

    var
        CountryMissingErr: Label 'Select the country before entering the license plate.';
        PlateTooLongErr: Label 'The plate %1 exceeds the maximum length of %2 characters for %3.', Comment = '%1=Plate, %2=MaxLength, %3=Country';
        InvalidPlateErr: Label 'The plate %1 does not match the pattern for %2. Expected format: %3.', Comment = '%1=Plate, %2=Country, %3=Format';
}
