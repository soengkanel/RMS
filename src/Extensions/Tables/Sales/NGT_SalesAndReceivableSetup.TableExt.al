tableextension 50161 NGT_SalesAndReceivableExt extends "Sales & Receivables Setup"
{
    fields
    {
        field(50101; "Tax Stamp Debit"; code[20])
        {
            TableRelation = "G/L Account" where("Account Type" = filter('Posting'));
        }
        field(50102; "Tax Stamp Credit"; code[20])
        {
            TableRelation = "G/L Account" where("Account Type" = filter('Posting'));
        }
        field(50103; "Tax stamp Per CASE"; Decimal)
        {
            DecimalPlaces = 6;
        }
        field(50104; "Tax stamp Per CNT"; Decimal)
        {
            DecimalPlaces = 6;
        }
        field(50105; "Tax stamp Per PK"; Decimal)
        {
            DecimalPlaces = 6;
        }
        field(50106; "Tax stamp Per TH"; Decimal)
        {
            DecimalPlaces = 6;
        }
        field(50107; "Posted Comm Invoice Nos."; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(50108; "Posted Comm Credit Memo Nos."; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(50005; ForSalesApproval; Boolean)
        {
            Caption = 'For Sales Credit Limit Approval';
            DataClassification = CustomerContent;
        }
        /*
        field(50108; "AWS Report ID"; Integer)
        {
            Caption = 'AWS Report ID';
            TableRelation = AllObjWithCaption."Object ID" WHERE("Object Type" = CONST(Report));

            trigger OnValidate()
            begin
                CalcFields("AWS Report Caption");
                if ("AWS Report ID" = 0) or ("AWS Report ID" <> xRec."AWS Report ID") then begin
                    Validate("AWS Custom Report Layout Code", '');
                    //Validate("Email Body Layout Code", '');
                end;
            end;
        }
        field(50109; "AWS Report Caption"; Text[250])
        {
            CalcFormula = Lookup(AllObjWithCaption."Object Caption" WHERE("Object Type" = CONST(Report),
                                                                           "Object ID" = FIELD("AWS Report ID")));
            Caption = 'AWS Report Caption';
            Editable = false;
            FieldClass = FlowField;
        }
        field(50110; "AWS Custom Report Layout Code"; Code[20])
        {
            Caption = 'AWS Custom Report Layout Code';
            TableRelation = "Custom Report Layout" WHERE(Code = FIELD("AWS Custom Report Layout Code"));

            trigger OnValidate()
            begin
                CalcFields("AWS Custom Report Description");
            end;
        }
        field(50111; "AWS Custom Report Description"; Text[250])
        {
            CalcFormula = Lookup("Custom Report Layout".Description WHERE(Code = FIELD("AWS Custom Report Layout Code")));
            Caption = 'AWS Custom Report Description';
            FieldClass = FlowField;
        }
        */
    }

}