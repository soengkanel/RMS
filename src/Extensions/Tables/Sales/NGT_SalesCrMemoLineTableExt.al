tableextension 50165 NGT_SalesCrMemoLine extends "Sales Cr.Memo Line"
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
    //Sales Cr.Memo Line (115)

    /* trigger OnInsert()
    var
        SalesReceiveSetup: Record "Sales & Receivables Setup";
    begin
        SalesReceiveSetup.Get();
        Rec."Tax Amount" := Rec."Line Amount" * SalesReceiveSetup."Tax stamp %";
    end; */

    var
        myInt: Integer;
}