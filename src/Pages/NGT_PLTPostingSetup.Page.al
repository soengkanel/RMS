//Cloud logic Clone
page 50145 "PLT Posting Setup"
{
    ApplicationArea = Basic, Suite;
    Caption = 'PLT Posting Setup';
    SourceTable = "PLT Posting Setup";
    PageType = List;
    UsageCategory = Administration;
    layout
    {
        area(content)
        {
            repeater(Control1500000)
            {
                ShowCaption = false;
                field("PLT Product Posting Group"; Rec."PLT Product Posting Group")
                {
                }
                field("PLT Base Rate"; Rec."PLT Base Rate")
                {
                }
                field("PLT %"; Rec."PLT %")
                {
                }
                field("PLT Line Amount %"; Rec."PLT Line Amount %")
                {
                }
                field("Payable PLT Account Code"; Rec."Payable PLT Account Code")
                {
                }
                field("PLT Expense Account Code"; Rec."PLT Expense Account Code")
                {
                }
                field("VAT Input Account"; Rec."VAT Input Account")
                {
                }
            }
        }
    }
}