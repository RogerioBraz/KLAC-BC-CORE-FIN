table 62210 "FMSBR 2E Import Buffer"
{
    Caption = '2E Import Buffer';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Import No."; Integer)
        {
            Caption = 'Import No.';
            DataClassification = CustomerContent;
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = CustomerContent;
        }
        field(3; "Excel Row No."; Integer)
        {
            Caption = 'Excel Row No.';
            DataClassification = CustomerContent;
        }

        // --- Identificação do contrato / item / veículo (origem 2E) ---
        field(10; "2E Contract Code"; Integer)
        {
            Caption = 'Código';
            DataClassification = CustomerContent;
        }
        field(11; "2E Aditivo"; Integer)
        {
            Caption = 'Aditivo';
            DataClassification = CustomerContent;
        }
        field(12; "2E Customer Name"; Text[100])
        {
            Caption = 'Cliente';
            DataClassification = CustomerContent;
        }
        field(13; "2E Segment Group"; Text[100])
        {
            Caption = 'Grupo de Segmento';
            DataClassification = CustomerContent;
        }
        field(14; "2E Segment"; Text[50])
        {
            Caption = 'Segmento';
            DataClassification = CustomerContent;
        }
        field(15; "2E Adjustment Frequency"; Text[20])
        {
            Caption = 'Frequência do Reajuste';
            DataClassification = CustomerContent;
        }
        field(16; "2E Item No."; Integer)
        {
            Caption = 'Item';
            DataClassification = CustomerContent;
        }
        field(17; "2E Plate"; Code[20])
        {
            Caption = 'Placa';
            DataClassification = CustomerContent;
        }
        field(18; "2E Chassi"; Code[30])
        {
            Caption = 'Chassi';
            DataClassification = CustomerContent;
        }
        field(19; "2E Renavam"; Code[20])
        {
            Caption = 'Renavam';
            DataClassification = CustomerContent;
        }
        field(20; "2E Monthly Value"; Decimal)
        {
            Caption = 'Valor Mensal';
            DataClassification = CustomerContent;
        }
        field(21; "2E Status"; Text[30])
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }

        // --- Datas ---
        field(30; "2E Created At"; DateTime)
        {
            Caption = 'Data de Cadastro';
            DataClassification = CustomerContent;
        }
        field(31; "2E Contract Opening Date"; Date)
        {
            Caption = 'Data de Abertura do Contrato';
            DataClassification = CustomerContent;
        }
        field(32; "2E Pickup Date"; Date)
        {
            Caption = 'Data da Retirada do Veículo pelo Cliente';
            DataClassification = CustomerContent;
        }
        field(33; "2E Yard Delivery Date"; Date)
        {
            Caption = 'Data de Entrega no Pátio';
            DataClassification = CustomerContent;
        }
        field(34; "2E Next Adjustment Date"; Date)
        {
            Caption = 'Data do Próximo Reajuste';
            DataClassification = CustomerContent;
        }
        field(35; "2E Return Date"; Date)
        {
            Caption = 'Data de Devolução';
            DataClassification = CustomerContent;
        }
        field(36; "2E Contract End Date"; Date)
        {
            Caption = 'Data de Final do Contrato';
            DataClassification = CustomerContent;
        }
        field(37; "2E Previous Contract End Date"; Date)
        {
            Caption = 'Data de Final do Contrato Anterior';
            DataClassification = CustomerContent;
        }
        field(38; "2E Current Contract End Date"; Date)
        {
            Caption = 'Data de Final do Contrato Atual';
            DataClassification = CustomerContent;
        }
        field(39; "2E Status Change At"; DateTime)
        {
            Caption = 'Data da Alteração do Status';
            DataClassification = CustomerContent;
        }

        // --- Condutor ---
        field(45; "2E Driver"; Text[150])
        {
            Caption = 'Condutor';
            DataClassification = CustomerContent;
        }
        field(46; "2E VIP"; Boolean)
        {
            Caption = 'VIP';
            DataClassification = CustomerContent;
        }
        field(47; "2E Driver Email"; Text[100])
        {
            Caption = 'Email do Condutor';
            DataClassification = CustomerContent;
        }

        // --- Veículo ---
        field(50; "2E Make"; Text[50])
        {
            Caption = 'Montadora';
            DataClassification = CustomerContent;
        }
        field(51; "2E Model"; Text[100])
        {
            Caption = 'Modelo';
            DataClassification = CustomerContent;
        }
        field(52; "2E Color"; Text[50])
        {
            Caption = 'Cor';
            DataClassification = CustomerContent;
        }
        field(53; "2E Tracker"; Boolean)
        {
            Caption = 'Rastreador';
            DataClassification = CustomerContent;
        }
        field(54; "2E Armored"; Boolean)
        {
            Caption = 'Blindado';
            DataClassification = CustomerContent;
        }
        field(55; "2E Insurance Spec"; Text[50])
        {
            Caption = 'Especificação do Seguro';
            DataClassification = CustomerContent;
        }
        field(56; "2E Registration State"; Code[10])
        {
            Caption = 'UF Emplacamento';
            DataClassification = CustomerContent;
        }

        // --- Cliente / filial ---
        field(60; "2E Customer Group"; Text[100])
        {
            Caption = 'Grupo de Cliente';
            DataClassification = CustomerContent;
        }
        field(61; "2E Main CNPJ"; Text[20])
        {
            Caption = 'CNPJ Principal';
            DataClassification = CustomerContent;
        }
        field(62; "2E Sales Channel"; Text[50])
        {
            Caption = 'Canal de Venda da Proposta';
            DataClassification = CustomerContent;
        }
        field(63; "2E Branch CNPJ"; Text[20])
        {
            Caption = 'CNPJ Filial';
            DataClassification = CustomerContent;
        }
        field(64; "2E Vehicle Branch"; Text[100])
        {
            Caption = 'Filial do Veículo';
            DataClassification = CustomerContent;
        }
        field(65; "2E Prospect Document"; Text[20])
        {
            Caption = 'Documento Prospect';
            DataClassification = CustomerContent;
        }

        // --- Terminação ---
        field(70; "2E Renewal"; Boolean)
        {
            Caption = 'Renovação';
            DataClassification = CustomerContent;
        }
        field(71; "2E Termination Type"; Text[30])
        {
            Caption = 'Tipo de Terminação';
            DataClassification = CustomerContent;
        }
        field(72; "2E Return Checklist"; Text[10])
        {
            Caption = 'Checklist de Devolução';
            DataClassification = CustomerContent;
        }

        // --- Controle do processo de importação ---
        field(90; Status; Enum "FMSBR 2E Import Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        field(91; "Error Message"; Text[250])
        {
            Caption = 'Error Message';
            DataClassification = CustomerContent;
        }
        field(92; Processed; Boolean)
        {
            Caption = 'Processed';
            DataClassification = CustomerContent;
        }
        field(93; "Contract No."; Code[20])
        {
            Caption = 'Contract No.';
            DataClassification = CustomerContent;
            TableRelation = "FMSBR Contract";
        }
        field(94; "Vehicle No."; Code[20])
        {
            Caption = 'Vehicle No.';
            DataClassification = CustomerContent;
            TableRelation = "FMSBR Vehicle";
        }
    }

    keys
    {
        key(PK; "Import No.", "Line No.")
        {
            Clustered = true;
        }
        key(ContractVehicle; "2E Contract Code", "2E Item No.", "2E Plate")
        {
        }
        key(Plate; "2E Plate")
        {
        }
        key(Chassi; "2E Chassi")
        {
        }
        key(Status; Status)
        {
        }
    }

    trigger OnInsert()
    begin
        if Status = Status::" " then
            Status := Status::Pending;
    end;
}
