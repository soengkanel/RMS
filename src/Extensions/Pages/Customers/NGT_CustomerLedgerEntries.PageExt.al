pageextension 50166 "NGT_CustomerLedgerEntries" extends "Customer Ledger Entries"
{
    layout
    {
        addafter("Currency Code")
        {
            field("Original Currency Factor07646"; Rec."Original Currency Factor")
            {
                ApplicationArea = All;
            }
        }
    }
}
