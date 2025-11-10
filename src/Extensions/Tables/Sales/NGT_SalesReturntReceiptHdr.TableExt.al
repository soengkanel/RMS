tableextension 50107 "SalesReturnReceiptHdr" extends "Return Receipt Header"
{
    fields
    {
        field(50002; "NameKH"; Text[150])
        {
            Caption = 'Name (KH)';
            DataClassification = ToBeClassified;
        }
        field(50003; "AddressKH"; Text[255])
        {
            Caption = 'Address (KH)';
            DataClassification = ToBeClassified;
        }
        field(50004; FOCCustomer; Boolean)
        {
            Caption = 'FOC Customer';
            DataClassification = CustomerContent;

        }
    }
}