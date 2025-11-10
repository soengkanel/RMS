pageextension 50101 "NGT_ChartOfAccounts" extends "Chart of Accounts"
{
    layout
    {
        addafter("Default Deferral Template Code")
        {
            field("Global Dimension 2 Code87639"; Rec."Global Dimension 2 Code")
            {
                ApplicationArea = All;
            }
            field("Global Dimension 1 Code92311"; Rec."Global Dimension 1 Code")
            {
                ApplicationArea = All;
            }
            field("WHT Product Posting Group"; Rec."WHT Prod. Posting Group")
            {
                ApplicationArea = All;
            }
        }
    }
}