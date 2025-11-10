tableextension 50141 "PurchInvLine" extends "Purch. Inv. Line"
{
    fields
    {
        field(50100; "WHT Business Posting Group"; Code[20])
        {

            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
            TableRelation = "WHT Business Posting Group";

        }
        field(50101; "WHT Product Posting Groups"; Code[20])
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
        field(50154; "TotalWHTAmount"; Decimal)
        {
            Caption = 'Total WHT Amount';
            CalcFormula = sum("Purch. Inv. Line"."WHT Amount" where("Document No." = field("No.")));
            Editable = false;
            FieldClass = FlowField;
        }
    }
    var
        myInt: Integer;
}