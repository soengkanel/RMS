pageextension 50193 "NGT_PostedSalesShipmentCard" extends "Posted Sales Shipment"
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
