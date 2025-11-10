//Cloud logic Clone
page 50147 UpdatePostedPurchaseInvoice
{
    ApplicationArea = all;
    PageType = List;
    UsageCategory = Administration;
    Caption = 'UpdatePostedPurchaseInvoice';
    SourceTable = UpdatePostedPurchaseInvoice;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Document No."; Rec."Document No.")
                {
                }
                field(WHTAmount; Rec.WHTAmount)
                {
                }
                field("WHTAmount(LCY)"; Rec."WHTAmount(LCY)")
                {
                }
                field(WHTEnable; Rec.WHTEnable)
                {
                }
                field(WHT_BusinessPostingGroup; Rec.WHT_BusinessPostingGroup)
                {
                }
                field(WHT_ProductPostingGroup; Rec.WHT_ProductPostingGroup)
                {
                }
                field("Line No."; Rec."Line No.")
                {
                }
                field("Payment Date"; Rec."Payment Date")
                {
                }
                field("Vendor Invoice Date"; Rec."Vendor Invoice Date")
                {
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Update)
            {
            }
        }
    }
}