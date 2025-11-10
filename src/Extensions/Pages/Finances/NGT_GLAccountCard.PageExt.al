pageextension 50146 "G/LAccountCard" extends "G/L Account Card"
{
    layout
    {
        addafter("Default Deferral Template Code")
        {
            field("WHT Bus. Posting Group"; Rec."WHT Bus. Posting Group")
            {
                ApplicationArea = All;
            }
            field("WHT Prod. Posting Group"; Rec."WHT Prod. Posting Group")
            {
                ApplicationArea = All;
            }
        }
    }
}