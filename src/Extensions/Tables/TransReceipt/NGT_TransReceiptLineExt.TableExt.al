tableextension 50002 TransReceiptLineExt extends "Transfer Receipt Line"
{
    fields
    {
        field(50000; "Posting Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = Lookup("Transfer Receipt Header"."Posting DAte" WHERE("No."=FIELD("Document No.")));
            Editable = false;
        }
    }
}
