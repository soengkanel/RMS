//boss
pageextension 50190 "NGT_PostedSalesInvoiceCard" extends "Posted Sales Invoice"
{
    layout
    {
        addbefore("No.")
        {
            field(FOCCustomer; Rec."FOCCustomer")
            {
                Caption = 'FOC Customer';
                ShowMandatory = true;
                Style = Strong;
                ApplicationArea = All;
                Importance = Standard;
                Visible = true;
            }
        }
    }

}
