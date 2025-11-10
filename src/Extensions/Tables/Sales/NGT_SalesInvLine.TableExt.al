tableextension 50163 NGT_SalesInvLineExt extends "Sales Invoice Line"
{
    fields
    {
        field(50101; "Tax Amount"; Decimal)
        {
            DecimalPlaces = 0 : 2;
        }
        field(50102; "FIFO Unit Cost"; Decimal)
        {
            DecimalPlaces = 0 : 5;
            Editable = false;
            Caption = 'FIFO Unit Cost';
        }
        field(60101; Comment; Text[1000])
        {
            Caption = 'Comment';
            Editable = true;
        }
    }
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