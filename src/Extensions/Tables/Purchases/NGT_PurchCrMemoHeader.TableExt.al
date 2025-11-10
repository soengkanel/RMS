tableextension 50102 "NGT_PurchCrMemoHdr" extends "Purch. Cr. Memo Hdr."
{
    fields
    {
        field(50000; "Price Including WHT"; Boolean)
        {
            Caption = 'Price Including WHT';
            DataClassification = ToBeClassified;
        }
        field(50001; "WHT Business Posting Group"; Code[20])
        {
            Caption = 'WHT Business Posting Posting Group';
            DataClassification = ToBeClassified;
        }
        field(50002; "NameKH"; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = ToBeClassified;
        }
        field(50003; "AddressKH"; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = ToBeClassified;
        }
    }
}