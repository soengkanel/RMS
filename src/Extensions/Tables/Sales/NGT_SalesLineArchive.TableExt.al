tableextension 50164 "NGT_SalesLineArchive" extends "Sales Line Archive"
{
    fields
    {
        field(50100; "FIFO Unit Cost"; Decimal)
        {
            Caption = 'FIFO Unit Cost';
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(50101; "Comment"; Text[1000])
        {
            Caption = 'Comment';
            Editable = false;
        }
    }
}