pageextension 50109 "NGT_SalesShipmentHeader" extends "Posted Sales Shipment"


{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("NameKH"; Rec.NameKH)
            {
                ApplicationArea = all;
                Caption = 'Name KH';
            }
        }
        addafter("Sell-to Address")
        {
            field("AddressKH"; Rec.AddressKH)
            {
                ApplicationArea = all;
                Caption = 'Address KH';
            }
        }
    }
}