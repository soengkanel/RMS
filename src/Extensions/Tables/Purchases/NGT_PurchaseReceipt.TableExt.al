tableextension 50105 "PurchaseReceipt" extends "Purch. Rcpt. Header"
{
    fields
    {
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
    }
}