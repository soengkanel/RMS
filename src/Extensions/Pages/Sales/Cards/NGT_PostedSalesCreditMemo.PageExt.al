pageextension 50192 "NGT_PostedSalesCreditMemoCard" extends "Posted Sales Credit Memo"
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
