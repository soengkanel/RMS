report 50145 PostedPurchaseInvoice
{
    WordLayout = 'src/Reports/Companies/NGD/Layouts/Words/PostedPurchaseInvoice.docx';
    Caption = 'Purchase Invoice';

    dataset
    {
        dataitem(PurchInvHeader; "Purch. Inv. Header")
        {
            dataitem(PurchInvLine; "Purch. Inv. Line")
            {
                column(No_PurchInvLine; 'Code[20]')
                {
                }
                column(LineNo_PurchInvLine; 'Integer')
                {
                }
                column(Description_PurchInvLine; 'Text[100]')
                {
                }
                column(Quantity_PurchInvLine; 'Decimal')
                {
                }
                column(DirectUnitCost_PurchInvLine; 'Decimal')
                {
                }
                column(LineAmount_PurchInvLine; 'Decimal')
                {
                }
            }
            dataitem(Totals; Integer)
            {
                column(TotalAmount; 'Decimal')
                {
                }
                column(TotalVATAmount; 'Decimal')
                {
                }
                column(TotalWHTAmount; 'Decimal')
                {
                }
                column(NetAmount; 'Decimal')
                {
                }
            }
            column(CompanyPicture; 'Blob')
            {
            }
            column(CompanyName; 'Text[100]')
            {
            }
            column(CompanyAddress; 'Text')
            {
            }
            column(CompanyVATRegNo; 'Text[20]')
            {
            }
            column(CompanyPhoneNo; 'Text[30]')
            {
            }
            column(No_PurchInvHeader; 'Code[20]')
            {
            }
            column(BuyfromVendorName_PurchInvHeader; 'Text[100]')
            {
            }
            column(BuyfromVendorName2_PurchInvHeader; 'Text[50]')
            {
            }
            column(BuyfromAddress_PurchInvHeader; 'Text[100]')
            {
            }
            column(BuyfromAddress2_PurchInvHeader; 'Text[50]')
            {
            }
            column(VATRegistrationNo_PurchInvHeader; 'Text[20]')
            {
            }
            column(BuyFromContactPhoneNo; 'Text[30]')
            {
            }
            column(PostingDate_PurchInvHeader; 'Text')
            {
            }
            column(DueDate_PurchInvHeader; 'Text')
            {
            }
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
    }
    var
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        BuyFromContact: Record Contact;
        Vendor: Record Vendor;
        LineNo: Integer;
        TotalAmount: Decimal;
        TotalVATAmount: Decimal;
        TotalWHTAmount: Decimal;
        NetAmount: Decimal;
        FirstLineHasBeenOutput: Boolean;
        VendorVATRegNo: Text[20];
        VendorPhoneNo: Text[30];
}