pageextension 50112 "NGT_SaleReturnOrder" extends "Sales Return Order"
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
    }
}