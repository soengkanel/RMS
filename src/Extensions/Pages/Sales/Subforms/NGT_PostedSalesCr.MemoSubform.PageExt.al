pageextension 50285 "NGT_PostedSalesCr.MemoSubform " extends "Posted Sales Cr. Memo Subform"
{
    layout
    {
        addafter("Unit Price")
        {
            field("FIFO Unit Cost"; Rec."FIFO Unit Cost")
            {
                ApplicationArea = All;
                Caption = 'FIFO Unit Cost';
                Description = 'FIFO Unit Cost';
                ToolTip = 'Displays the FIFO Unit Cost associated with this reservation.';
                DecimalPlaces = 0 : 5;
                Editable = false; // Set to true if you want this field to be editable
            }
        }
        addafter(Description)
        {
            field(Comment; Rec.Comment)
            {
                ApplicationArea = all;
                Editable = true;
            }
        }


    }
}