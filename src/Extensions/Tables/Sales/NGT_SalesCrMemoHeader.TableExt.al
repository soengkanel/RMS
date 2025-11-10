tableextension 50104 "SalesCrMemoHeader" extends "Sales Cr.Memo Header"
{
    fields
    {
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
        field(50004; FOCCustomer; Boolean)
        {
            Caption = 'FOC Customer';
            DataClassification = CustomerContent;

        }
    }
}