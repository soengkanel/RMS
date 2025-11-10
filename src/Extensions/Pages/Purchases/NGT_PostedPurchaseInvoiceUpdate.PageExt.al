pageextension 50198 "NGT_PPIUpdate" extends "Posted Purch. Invoice - Update"
{
    layout
    {
        addafter("Buy-from Vendor Name")
        {
            field("AddressKH"; Rec.AddressKH)
            {
                ApplicationArea = All;
                Caption = 'Address (KH)';
                ToolTip = 'Address (KH)';
            }
            field("NameKH"; Rec.NameKH)
            {
                ApplicationArea = All;
                Caption = 'Name (KH)';
                ToolTip = 'Name (KH)';
            }
        }
        addafter("Posting Description")
        {
            field("Vendor Invoice Date"; Rec."Vendor Invoice Date")
            {
                ApplicationArea = All;
                Caption = 'Vendor Invoice Date';
            }
            field("Payment Date"; Rec."Payment Date")
            {
                ApplicationArea = All;
                Caption = 'Payment Date';
            }
        }
    }
}