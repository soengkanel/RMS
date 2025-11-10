pageextension 50108 "NGT_PostedSalesCrHeader" extends "Posted Sales Credit Memo"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("Sell-to Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
    }
}