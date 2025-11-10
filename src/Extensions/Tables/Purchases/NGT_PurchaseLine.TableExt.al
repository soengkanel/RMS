tableextension 50149 "NGT_PurchaseLineExt" extends "Purchase Line"
{
    fields
    {
        field(50100; "WHT Business Posting Group"; Code[20])
        {
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
            TableRelation = "WHT Business Posting Group";
            //TableRelation = if (Type = CONST("G/L ACCOUNT")) "WHT Business Posting Group";
            //ValidateTableRelation = false;
        }
        field(50101; "WHT Product Posting Group"; Code[20])
        {
            Caption = 'WHT Product Posting Group';
            DataClassification = ToBeClassified;
            TableRelation = "WHT Product Posting Group";
        }
        field(50102; "WHT Amount"; Decimal)
        {
            Caption = 'WHT Amount';
            DataClassification = ToBeClassified;
        }
        field(50103; "WHT Amount LCY"; Decimal)
        {
            Caption = 'Total WHT Amount';
            DataClassification = ToBeClassified;
        }
        field(50153; "WHT Absorb Base"; Decimal)
        {
            Caption = 'WHT Absorb Base';
            DataClassification = ToBeClassified;
        }
    }
    var
        whtRec: Record "WHT Posting Setup";
}