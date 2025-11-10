pageextension 50163 "NGT_ItemJournal" extends "Item Journal"
{
    layout
    {
        addafter(Description)
        {
            field("Reason Code31692"; Rec."Reason Code")
            {
                ApplicationArea = All;
            }
        }
        addfirst(Control1)
        {
            field("Line No."; Rec."Line No.")
            {
                ApplicationArea = All;
            }
        }
    }
}
