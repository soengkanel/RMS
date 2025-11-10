pageextension 50105 "NGT_SalesInvoice" extends "Sales Invoice"
{
    layout
    {
        addbefore("Sell-to Customer No.")
        {
            field(FOCCustomer; Rec."FOCCustomer")
            {
                Caption = 'FOC Customer';
                ShowMandatory = true;
                Style = Strong;
                ApplicationArea = All;
                Importance = Promoted;
                Visible = true;
            }
        }
        addafter("Sell-to Customer Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addbefore("Sell-to Address")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
    }
}