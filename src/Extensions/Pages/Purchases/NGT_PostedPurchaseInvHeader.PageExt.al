pageextension 50147 "NGT_PostedPurchaseInvHeader" extends "Posted Purchase Invoice"
{
    layout
    {
        // Add changes to page layout here
        // addafter("Due Date")
        // {
        // }
        addafter("Vendor Invoice No.")
        {
            field("Vendor Invoice Date"; Rec."Vendor Invoice Date")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field("Payment Date"; Rec."Payment Date")
            {
                ApplicationArea = All;
                Caption = 'Payment Date';
                Editable = false;
            }
        }
        addafter("Buy-from Vendor Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("Buy-from Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("Creditor No.")
        {
            field("Price Including WHT"; Rec."Price Including WHT")
            {
                ApplicationArea = All;
                Visible = false;
            }
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                ApplicationArea = All;
                Caption = 'WHT Business Posting Group';
                Description = 'WHT Business Posting Group';
                ToolTip = 'Specifies WHT Business Posting Group';
                Visible = false;
            }
        }
    }
}