tableextension 50143 "NGT_SalesInvoiceHeaderExt" extends "Sales Invoice Header"
{
    fields
    {
        field(50101; "Posted Tax Document No."; Code[20])
        {
            Caption = 'Posted Tax Document No.';
        }
        field(50143; "WHTBusinessPostingGroup"; Code[20])
        {
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
        }
        field(50002; "NameKH"; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50003; "AddressKH"; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }
        field(50004; FOCCustomer; Boolean)
        {
            Caption = 'FOC Customer';
            DataClassification = CustomerContent;

        }
    }
}