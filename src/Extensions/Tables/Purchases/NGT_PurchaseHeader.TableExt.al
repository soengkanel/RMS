tableextension 50146 "NGT_PurchaseHeaderExt" extends "Purchase Header"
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
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
            TableRelation = "WHT Business Posting Group";
        }

        field(50002; NameKH; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }

        field(50003; AddressKH; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }

        field(50151; "Payment Date"; Date)
        {
            Caption = 'Payment Date';
        }

        field(50150; "Vendor Invoice Date"; Date)
        {
            Caption = 'Vendor Invoice Date';
        }

    }
}