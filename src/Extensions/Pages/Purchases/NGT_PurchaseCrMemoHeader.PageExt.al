pageextension 50106 "NGT_PurchaseCrMemoHeader" extends "Purchase Credit Memo"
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
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                Editable = true;
                ApplicationArea = All;
                Visible = false;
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