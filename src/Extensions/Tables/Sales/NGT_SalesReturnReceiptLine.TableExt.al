tableextension 50166 NGT_SalesReturnReceiptLine extends "Return Receipt Line"
{
    fields
    {
        field(50102; "FIFO Unit Cost"; Decimal)
        {
            DecimalPlaces = 0 : 5;
            Editable = false;
            Caption = 'FIFO Unit Cost';
        }
        field(50103; "Comment"; Text[1000])
        {
            Caption = 'Comment';
            Editable = true;
        }
    }
    var
        myInt: Integer;
}