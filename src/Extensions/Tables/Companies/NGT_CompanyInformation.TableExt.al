tableextension 50153 "NGT_CompanyInformation" extends "Company Information"
{
    fields
    {
        field(50150; NameKH; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50151; AddressKH; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }
        field(50152; CompanyBankAccountNoKHR; Text[250])
        {
            Caption = 'Bank Account (KHR)';
            DataClassification = CustomerContent;
        }
    }
}
