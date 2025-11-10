pageextension 50154 "NGT_PostedPurchaseInvoice" extends "Posted Purchase Invoices"
{
    layout
    {
        //Add changes to page layout here
        addafter("Due Date")
        {
            field("Payment Date"; Rec."Payment Date")
            {
                ApplicationArea = All;
            }
        }
    }
}
