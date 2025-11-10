pageextension 50111 "NGT_SaleCreditMemo" extends "Sales Credit Memo"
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