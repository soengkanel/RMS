tableextension 50100 "GLEntry" extends "G/L Entry"
{
    fields
    {
        field(50100; "WHT Business Posting Group"; code[20])
        {
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
            TableRelation = "WHT Business Posting Group";
        }
        field(50101; "Product Posting Group"; Code[20])
        {
            Caption = 'WHT Product Posting Group';
            DataClassification = ToBeClassified;
        }
        field(50102; "PLT Posting Group"; code[20])
        {
            Caption = 'WHT Product Posting Group';
            DataClassification = ToBeClassified;
        }
    }
}