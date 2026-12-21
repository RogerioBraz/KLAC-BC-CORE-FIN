codeunit 62210 "FMSBR 2E Import Mgt"
{
    // Importa o extrato "Contrato Item Veiculo" do sistema 2E para a tabela
    // de staging "FMSBR 2E Import Buffer". A populacao das tabelas
    // definitivas (FMSBR Contract / FMSBR Vehicle) e uma etapa separada.

    /// Abre o dialogo de arquivo do navegador, importa e devolve o numero do
    /// lote (0 = cancelado).
    ///
    /// Sequencia obrigatoria em SaaS:
    ///   UploadIntoStream -> copia para o Temp Blob -> SelectSheetsNameStream
    ///   (o InStream do upload e CONSUMIDO nessa leitura) -> novo InStream do
    ///   blob -> OpenBookStream(InStream, nome da aba) -> ReadSheet().
    ///
    /// Dois cuidados que ja causaram erro em producao:
    ///  1. OpenBookStream com nome de aba VAZIO e recusado pelo BC; o leitor
    ///     DotNet fica sem instancia e o ReadSheet estoura
    ///     "A DotNet variable has not been instantiated".
    ///  2. Sem ReadSheet() o buffer fica vazio e a busca do cabecalho falha.
    procedure ImportInteractive(): Integer
    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        FileManagement: Codeunit "File Management";
        TempBlob: Codeunit "Temp Blob";
        InStream: InStream;
        ClientFileName: Text;
        SheetName: Text;
        ImportNo: Integer;
    begin
        // BLOBImportWithFilter e cloud-safe e deixa o arquivo no Temp Blob,
        // que pode ser lido quantas vezes for preciso (o InStream de um
        // UploadIntoStream e consumido na primeira leitura).
        FileManagement.BLOBImportWithFilter(TempBlob, 'Select the 2E spreadsheet', ClientFileName,
                                            'Excel Files (*.xlsx;*.xls)|*.xlsx;*.xls', 'xlsx');
        if not TempBlob.HasValue() then
            exit(0);

        SheetName := ResolveSheetName(TempBlob);
        if SheetName = '' then
            Error(NoSheetErr);

        Clear(ExcelBuffer);
        TempBlob.CreateInStream(InStream);
        ExcelBuffer.OpenBookStream(InStream, SheetName);
        ExcelBuffer.ReadSheet();

        ImportNo := NextImportNo();
        RemoveImport(ImportNo);
        ImportRows(ExcelBuffer, ImportNo);

        exit(ImportNo);
    end;

    /// Deixa o usuario escolher a aba; se ele nao escolher, usa a primeira.
    local procedure ResolveSheetName(var TempBlob: Codeunit "Temp Blob"): Text
    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        InStream: InStream;
        SheetName: Text;
    begin
        TempBlob.CreateInStream(InStream);
        SheetName := ExcelBuffer.SelectSheetsNameStream(InStream);
        if SheetName <> '' then
            exit(CopyStr(SheetName, 1, 250));

        exit(FirstSheetName(TempBlob));
    end;

    local procedure FirstSheetName(var TempBlob: Codeunit "Temp Blob"): Text
    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        InStream: InStream;
        NameValueBuffer: Record "Name/Value Buffer" temporary;
    begin
        TempBlob.CreateInStream(InStream);
        if not ExcelBuffer.GetSheetsNameListFromStream(InStream, NameValueBuffer) then
            exit('');

        NameValueBuffer.SetRange(ID, 0);
        if NameValueBuffer.FindFirst() then
            exit(CopyStr(NameValueBuffer.Value, 1, 250));

        exit('');
    end;

    local procedure RemoveImport(ImportNo: Integer)
    var
        Buffer: Record "FMSBR 2E Import Buffer";
    begin
        Buffer.SetRange("Import No.", ImportNo);
        Buffer.DeleteAll();
    end;

    /// Devolve a quantidade de linhas gravadas no lote.
    procedure ImportLineCount(ImportNo: Integer): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
    begin
        Buffer.SetRange("Import No.", ImportNo);
        exit(Buffer.Count());
    end;

    local procedure ImportRows(var ExcelBuffer: Record "Excel Buffer" temporary; ImportNo: Integer)
    var
        Buffer: Record "FMSBR 2E Import Buffer";
        ColMap: Dictionary of [Integer, Integer];
        HeaderRowNo: Integer;
        CurrentRowNo: Integer;
        RowValues: Dictionary of [Integer, Text];
        LineNo: Integer;
        CellText: Text;
    begin
        HeaderRowNo := FindHeaderRow(ExcelBuffer);
        if HeaderRowNo = 0 then
            Error(HeaderNotFoundErr, BufferRowCount(ExcelBuffer), BufferColumnCount(ExcelBuffer), FirstRowsText(ExcelBuffer));

        BuildColumnMap(ExcelBuffer, HeaderRowNo, ColMap);
        if ColMap.Count() = 0 then
            Error(NoColumnsErr);

        Clear(RowValues);
        CurrentRowNo := 0;

        ExcelBuffer.Reset();
        if not ExcelBuffer.FindSet() then
            exit;

        repeat
            // Fecha a linha anterior quando muda o numero da linha.
            if (CurrentRowNo <> 0) and (ExcelBuffer."Row No." <> CurrentRowNo) then begin
                if not IsEmptyRow(RowValues) then begin
                    LineNo += 1;
                    Buffer.Init();
                    Buffer."Import No." := ImportNo;
                    Buffer."Line No." := LineNo;
                    Buffer."Excel Row No." := CurrentRowNo;
                    CopyRowValues(Buffer, RowValues);
                    Buffer.Insert();
                end;
                Clear(RowValues);
            end;

            CurrentRowNo := ExcelBuffer."Row No.";

            if CurrentRowNo > HeaderRowNo then begin
                // "Cell Value as Text" ja devolve o texto da celula; a chave do
                // ColMap e o nome do campo, entao o valor vai pelo Add certo.
                CellText := ExcelBuffer."Cell Value as Text";
                if CellText <> '' then
                    if ColMap.ContainsKey(ExcelBuffer."Column No.") then
                        RowValues.Add(ColMap.Get(ExcelBuffer."Column No."), CellText);
            end;
        until ExcelBuffer.Next() = 0;

        // Ultima linha do arquivo.
        if not IsEmptyRow(RowValues) then begin
            LineNo += 1;
            Buffer.Init();
            Buffer."Import No." := ImportNo;
            Buffer."Line No." := LineNo;
            Buffer."Excel Row No." := CurrentRowNo;
            CopyRowValues(Buffer, RowValues);
            Buffer.Insert();
        end;
    end;

    /// Quantas linhas o ReadSheet trouxe (para diagnostico).
    local procedure BufferRowCount(var ExcelBuffer: Record "Excel Buffer" temporary): Integer
    var
        Buffer: Record "Excel Buffer" temporary;
    begin
        Buffer.Copy(ExcelBuffer);
        Buffer.Reset();
        if Buffer.FindLast() then
            exit(Buffer."Row No.");
        exit(0);
    end;

    /// Quantas colunas o ReadSheet trouxe (para diagnostico).
    local procedure BufferColumnCount(var ExcelBuffer: Record "Excel Buffer" temporary): Integer
    var
        Buffer: Record "Excel Buffer" temporary;
    begin
        Buffer.Copy(ExcelBuffer);
        Buffer.Reset();
        Buffer.SetCurrentKey("Column No.");
        if Buffer.FindLast() then
            exit(Buffer."Column No.");
        exit(0);
    end;

    /// Mostra o conteudo das primeiras linhas, para saber o que veio do arquivo.
    local procedure FirstRowsText(var ExcelBuffer: Record "Excel Buffer" temporary): Text
    var
        Buffer: Record "Excel Buffer" temporary;
        Result: Text;
        RowNo: Integer;
    begin
        Buffer.Copy(ExcelBuffer);
        Buffer.Reset();
        Buffer.SetRange("Row No.", 1, 5);
        Buffer.SetRange("Column No.", 1, 4);
        if not Buffer.FindSet() then
            exit('');

        repeat
            if Buffer."Row No." <> RowNo then begin
                RowNo := Buffer."Row No.";
                Result := Result + ' | L' + Format(RowNo) + ': ';
            end;
            Result := Result + CopyStr(Buffer."Cell Value as Text", 1, 20) + ';';
            if StrLen(Result) > 240 then
                break;
        until Buffer.Next() = 0;

        exit(CopyStr(Result, 1, 250));
    end;

    local procedure IsEmptyRow(var RowValues: Dictionary of [Integer, Text]): Boolean
    var
        Value: Text;
    begin
        if RowValues.Count() = 0 then
            exit(true);

        foreach Value in RowValues.Values() do
            if Value <> '' then
                exit(false);

        exit(true);
    end;

    /// Procura a linha de cabecalho: a primeira (nas 20 primeiras) com pelo
    /// menos 5 colunas conhecidas.
    local procedure FindHeaderRow(var ExcelBuffer: Record "Excel Buffer" temporary): Integer
    var
        CurrentRowNo: Integer;
        Hits: Integer;
        FoundRow: Integer;
    begin
        ExcelBuffer.Reset();
        if not ExcelBuffer.FindSet() then
            exit(0);

        repeat
            if ExcelBuffer."Row No." > 20 then
                break;

            if ExcelBuffer."Row No." <> CurrentRowNo then begin
                if (CurrentRowNo <> 0) and (Hits >= 5) then begin
                    FoundRow := CurrentRowNo;
                    break;
                end;
                CurrentRowNo := ExcelBuffer."Row No.";
                Hits := 0;
            end;

            if FieldNoFromHeader(ExcelBuffer."Cell Value as Text") <> 0 then
                Hits += 1;
        until ExcelBuffer.Next() = 0;

        if (FoundRow = 0) and (Hits >= 5) then
            FoundRow := CurrentRowNo;

        exit(FoundRow);
    end;

    local procedure BuildColumnMap(var ExcelBuffer: Record "Excel Buffer" temporary; HeaderRowNo: Integer; var ColMap: Dictionary of [Integer, Integer])
    var
        FieldNo: Integer;
    begin
        ExcelBuffer.Reset();
        ExcelBuffer.SetRange("Row No.", HeaderRowNo);
        if not ExcelBuffer.FindSet() then
            exit;

        repeat
            FieldNo := FieldNoFromHeader(ExcelBuffer."Cell Value as Text");
            if FieldNo <> 0 then
                if not ColMap.ContainsKey(ExcelBuffer."Column No.") then
                    ColMap.Add(ExcelBuffer."Column No.", FieldNo);
        until ExcelBuffer.Next() = 0;
    end;

    /// Mapa cabecalho do 2E -> numero do campo na tabela de staging.
    local procedure FieldNoFromHeader(CellText: Text): Integer
    begin
        case NormalizeHeader(CellText) of
            'CODIGO':
                exit(10);
            'ADITIVO':
                exit(11);
            'CLIENTE':
                exit(12);
            'GRUPODESEGMENTO':
                exit(13);
            'SEGMENTO':
                exit(14);
            'FREQUENCIADEREAJUSTE':
                exit(15);
            'ITEM':
                exit(16);
            'PLACA':
                exit(17);
            'CHASSI':
                exit(18);
            'RENAVAM':
                exit(19);
            'VALORMENSAL':
                exit(20);
            'STATUS':
                exit(21);
            'DATADECADASTRO':
                exit(30);
            'DATADEABERTURADOCONTRATO':
                exit(31);
            'DATADARETIRADADOVEICULOPELOCLIENTE':
                exit(32);
            'DATADEENTREGANOPATIO':
                exit(33);
            'DATADOPROXIMOREJUSTE':
                exit(34);
            'DATADEDEVOLUCAO':
                exit(35);
            'DATADEFINALDOCONTRATO':
                exit(36);
            'DATADEFINALDOCONTRATOANTERIOR':
                exit(37);
            'DATADEFINALDOCONTRATOATUAL':
                exit(38);
            'DATADAALTERACAODOSTATUS':
                exit(39);
            'CONDUTOR':
                exit(45);
            'VIP':
                exit(46);
            'EMAILDOCONDUTOR':
                exit(47);
            'MONTADORA':
                exit(50);
            'MODELO':
                exit(51);
            'COR':
                exit(52);
            'RASTREADOR':
                exit(53);
            'BLINDADO':
                exit(54);
            'ESPECIFICACAODOSEGURO':
                exit(55);
            'UFEMPLACAMENTO':
                exit(56);
            'GRUPODECLIENTE':
                exit(60);
            'CNPJPRINCIPAL':
                exit(61);
            'CANALDEVENDADAPROPOSTA':
                exit(62);
            'CNPJFILIAL':
                exit(63);
            'FILIALDOVEICULO':
                exit(64);
            'DOCUMENTOPROSPECT':
                exit(65);
            'RENOVACAO':
                exit(70);
            'TIPODETERMINACAO':
                exit(71);
            'CHECKLISTDEDEVOLUCAO':
                exit(72);
        end;
        exit(0);
    end;

    /// Remove acentos, espacos, pontos e hifens e passa para maiusculas,
    /// para comparar o cabecalho sem depender da grafia do 2E.
    local procedure NormalizeHeader(CellText: Text): Text
    var
        Value: Text;
    begin
        Value := UpperCase(CellText.Trim());
        Value := Value.Replace('Á', 'A');
        Value := Value.Replace('À', 'A');
        Value := Value.Replace('Ã', 'A');
        Value := Value.Replace('Â', 'A');
        Value := Value.Replace('Ä', 'A');
        Value := Value.Replace('É', 'E');
        Value := Value.Replace('È', 'E');
        Value := Value.Replace('Ê', 'E');
        Value := Value.Replace('Ë', 'E');
        Value := Value.Replace('Í', 'I');
        Value := Value.Replace('Ì', 'I');
        Value := Value.Replace('Î', 'I');
        Value := Value.Replace('Ï', 'I');
        Value := Value.Replace('Ó', 'O');
        Value := Value.Replace('Ò', 'O');
        Value := Value.Replace('Õ', 'O');
        Value := Value.Replace('Ô', 'O');
        Value := Value.Replace('Ö', 'O');
        Value := Value.Replace('Ú', 'U');
        Value := Value.Replace('Ù', 'U');
        Value := Value.Replace('Û', 'U');
        Value := Value.Replace('Ü', 'U');
        Value := Value.Replace('Ç', 'C');
        Value := Value.Replace(' ', '');
        Value := Value.Replace('.', '');
        Value := Value.Replace('-', '');
        exit(Value);
    end;

    local procedure CopyRowValues(var Buffer: Record "FMSBR 2E Import Buffer"; var RowValues: Dictionary of [Integer, Text])
    var
        FieldNo: Integer;
        CellText: Text;
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.GetTable(Buffer);
        foreach FieldNo in RowValues.Keys() do begin
            CellText := RowValues.Get(FieldNo);
            FldRef := RecRef.Field(FieldNo);
            if FldRef.Number() = 0 then
                continue;

            case FldRef.Type of
                FieldType::Integer:
                    FldRef.Validate(ParseInteger(CellText));
                FieldType::Decimal:
                    FldRef.Validate(ParseDecimal(CellText));
                FieldType::Date:
                    FldRef.Validate(ParseDate(CellText));
                FieldType::DateTime:
                    FldRef.Validate(ParseDateTime(CellText));
                FieldType::Boolean:
                    FldRef.Validate(ParseBoolean(CellText));
                FieldType::Code:
                    FldRef.Validate(CopyStr(CellText, 1, FldRef.Length()));
                FieldType::Text:
                    FldRef.Validate(CopyStr(CellText, 1, FldRef.Length()));
            end;
        end;
        RecRef.SetTable(Buffer);
    end;

    local procedure ParseInteger(CellText: Text): Integer
    begin
        exit(Round(ParseDecimal(CellText), 1));
    end;

    /// Converte texto em decimal sem depender da cultura do servidor.
    /// Regra: o ULTIMO separador (ponto ou virgula) e o decimal quando aparece
    /// uma unica vez; pontos repetidos ou com 3 digitos finais sao milhar.
    /// Exemplos: "3.313,52" -> 3313.52 | "3313.52" -> 3313.52
    ///           "1,234.56" -> 1234.56 | "1.234.567" -> 1234567
    local procedure ParseDecimal(CellText: Text): Decimal
    var
        Value: Text;
        Dec: Decimal;
        PosDot: Integer;
        PosComma: Integer;
        DigitsAfter: Integer;
    begin
        Value := CellText.Trim();
        Value := Value.Replace('R$', '');
        Value := Value.Replace(' ', '');
        Value := Value.Replace('%', '');
        Value := Value.Replace('+', '');
        if Value = '' then
            exit(0);

        PosDot := Value.LastIndexOf('.');
        PosComma := Value.LastIndexOf(',');

        if (PosDot > 0) and (PosComma > 0) then begin
            // Os dois presentes: o que vier por ultimo e o decimal.
            if PosComma > PosDot then begin
                Value := Value.Replace('.', '');
                Value := Value.Replace(',', '.');
            end
            else
                Value := Value.Replace(',', '');
        end
        else
            if PosComma > 0 then begin
                // So virgula: se houver mais de uma, as anteriores sao milhar.
                if Value.Split(',').Count() > 2 then
                    Value := Value.Replace(',', '');
                Value := Value.Replace(',', '.');
            end
            else
                if PosDot > 0 then begin
                    // So ponto: multiplos pontos, ou exatamente 3 digitos finais,
                    // sao separador de milhar.
                    DigitsAfter := StrLen(Value) - PosDot - 1;
                    if (Value.Split('.').Count() > 2) or (DigitsAfter = 3) then
                        Value := Value.Replace('.', '');
                end;

        if Evaluate(Dec, Value) then
            exit(Dec);

        exit(0);
    end;

    /// Aceita "dd/mm/aaaa", "aaaa-mm-dd" e o serial do Excel (OADate).
    local procedure ParseDate(CellText: Text): Date
    var
        Value: Text;
        Parts: List of [Text];
        Serial: Decimal;
        Day: Integer;
        Month: Integer;
        Year: Integer;
    begin
        Value := CellText.Trim();
        if Value = '' then
            exit(0D);

        // Descarta a hora, se houver.
        Value := Value.Split(' ').Get(1);

        if Value.Contains('/') then begin
            Parts := Value.Split('/');
            if Parts.Count() = 3 then begin
                Day := ParseInteger(Parts.Get(1));
                Month := ParseInteger(Parts.Get(2));
                Year := ParseInteger(Parts.Get(3));
                if Year < 100 then
                    Year += 2000;
                exit(BuildDate(Day, Month, Year));
            end;
        end;

        if Value.Contains('-') then begin
            Parts := Value.Split('-');
            if Parts.Count() = 3 then begin
                Year := ParseInteger(Parts.Get(1));
                Month := ParseInteger(Parts.Get(2));
                Day := ParseInteger(Parts.Get(3));
                if Year < 100 then
                    Year += 2000;
                exit(BuildDate(Day, Month, Year));
            end;
        end;

        // Serial do Excel (dias desde 30/12/1899).
        Serial := ParseDecimal(Value);
        if (Serial > 1) and (Serial < 100000) then
            exit(DMY2DATE(30, 12, 1899) + Round(Serial, 1));

        exit(0D);
    end;

    local procedure BuildDate(Day: Integer; Month: Integer; Year: Integer): Date
    begin
        if (Day < 1) or (Day > 31) or (Month < 1) or (Month > 12) or (Year < 1900) or (Year > 2200) then
            exit(0D);

        exit(DMY2DATE(Day, Month, Year));
    end;

    local procedure ParseDateTime(CellText: Text): DateTime
    var
        Value: Text;
        Parts: List of [Text];
        DayPart: Date;
        TimePart: Time;
    begin
        Value := CellText.Trim();
        if Value = '' then
            exit(0DT);

        Parts := Value.Split(' ');
        DayPart := ParseDate(Parts.Get(1));
        if DayPart = 0D then
            exit(0DT);

        if Parts.Count() >= 2 then begin
            TimePart := ParseTime(Parts.Get(2));
            exit(CreateDateTime(DayPart, TimePart));
        end;

        exit(CreateDateTime(DayPart, 0T));
    end;

    /// Aceita "hh:mm" e "hh:mm:ss" via Evaluate (que entende o formato Time).
    local procedure ParseTime(CellText: Text): Time
    var
        Value: Text;
        TimeVal: Time;
    begin
        Value := CellText.Trim();
        if Value = '' then
            exit(0T);

        if Evaluate(TimeVal, Value) then
            exit(TimeVal);

        exit(0T);
    end;

    local procedure ParseBoolean(CellText: Text): Boolean
    var
        Value: Text;
    begin
        Value := UpperCase(CellText.Trim());
        exit((Value = 'TRUE') or (Value = 'SIM') or (Value = 'S') or (Value = '1') or (Value = 'YES'));
    end;

    local procedure NextImportNo(): Integer
    var
        Buffer: Record "FMSBR 2E Import Buffer";
    begin
        if Buffer.FindLast() then
            exit(Buffer."Import No." + 1);
        exit(1);
    end;

    var
        HeaderNotFoundErr: Label 'Header row not found. The file returned %1 row(s) and %2 column(s). Content read: %3', Comment = '%1 = rows, %2 = columns, %3 = first rows';
        NoColumnsErr: Label 'No known column was found in the spreadsheet header.';
        EmptyFileErr: Label 'The selected file is empty or could not be read.';
        NoSheetErr: Label 'No worksheet was found in the selected file.';
}
