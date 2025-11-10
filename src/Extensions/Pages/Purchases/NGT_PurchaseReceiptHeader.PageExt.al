pageextension 50107 "NGT_PurchaseReceiptHdr" extends "Posted Purchase Receipt"
{
    layout
    {
        // Add changes to page layout here
        addafter("Buy-from Vendor Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
                Caption = 'Name (KH)';
                Description = 'Khmer Vendor Name';
                ToolTip = 'Specifies Khmer Vendor Name';
                Editable = true;
            }
        }
        addafter("Buy-from Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
                Caption = 'Address (KH)';
                Description = 'Khmer Vendor Address';
                ToolTip = 'Specifies Khmer Vendor Address';
                Editable = true;
            }
        }
    }
}