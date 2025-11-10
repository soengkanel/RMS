pageextension 50102 "NGT_GeneraledgerEntries" extends "General Ledger Entries"
{
    layout
    {
        addafter("Gen. Prod. Posting Group")
        {
            field("Additional-Currency Amount34591"; Rec."Additional-Currency Amount")
            {
                ApplicationArea = All;
            }
        }
    }
}