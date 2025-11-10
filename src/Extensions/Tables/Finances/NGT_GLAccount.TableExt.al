tableextension 50147 "NGT_GLAccount" extends "G/L Account"
{
    fields
    {
        field(50000; "WHT Bus. Posting Group"; Code[20])
        {
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
        }
        field(50001; "WHT Prod. Posting Group"; Code[20])
        {
            Caption = 'WHT Product Posting Group';
            DataClassification = ToBeClassified;
        }
    }
}