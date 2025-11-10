tableextension 50160 "GenJournalLineExt" extends "Gen. Journal Line"
{
    fields
    {
        field(50100; "OriginalAmount"; Decimal)
        {
            Caption = 'Original Amount';
            DataClassification = ToBeClassified; // Adjust as per your requirements
            Editable = false;
        }
        field(50101; "OriginalCurrency"; Text[10])
        {
            Caption = 'Original Currency';
            DataClassification = ToBeClassified; // Adjust as per your requirements
            Editable = false;
        }
    }
}
