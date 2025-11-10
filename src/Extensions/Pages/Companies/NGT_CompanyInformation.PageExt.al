pageextension 50171 "NGT_CompanyInformation" extends "Company Information"
{
    layout
    {
        addafter(Name)
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
                Caption = 'Name (KH)';
                Description = 'Khmer Company Name';
                ToolTip = 'Specifies Khmer Company Name';
                Editable = true;
            }
        }
        addafter("Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
                Caption = 'Address(KH)';
                Description = 'Khmer Company Address';
                ToolTip = 'Specifies Khmer Company Address';
                Editable = true;
            }
        }
        addafter("Bank Account No.")
        {
            field(CompanyBankAccountNoKHR; Rec.CompanyBankAccountNoKHR)
            {
                ApplicationArea = All;
                Caption = 'Bank Account No. (KHR)';
                Description = 'Bank Account Khmer Riel';
                ToolTip = 'Specifies Bank Account in KHR';
                Editable = true;
            }
        }
    }
}
