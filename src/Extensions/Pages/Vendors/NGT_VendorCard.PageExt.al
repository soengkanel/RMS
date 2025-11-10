pageextension 50141 "NGT_VendorCard" extends "Vendor Card"
{
    layout
    {
        addafter("Name 2")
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
        addafter("Address 2")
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
        // Add changes to page layout here
        addafter("Posting Details")
        {
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'WHT Business Posting Group';
                ToolTip = 'Specifies a WHT business posting group.';
                Description = 'WHT Business Posting Group';
                Editable = true;
                Visible = false;
            }
        }
    }
    var
        myInt: Integer;
}