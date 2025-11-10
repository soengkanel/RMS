pageextension 50195 "NGT_PostedReturnReceiptCard" extends "Posted Return Receipt"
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
