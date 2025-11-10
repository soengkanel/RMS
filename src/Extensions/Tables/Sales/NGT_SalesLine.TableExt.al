tableextension 50156 "NGT_SalesLine" extends "Sales Line"
{
    fields
    {

        field(50150; "NG_Status"; Enum "Sales Document Status")
        {
            CalcFormula = Lookup("Sales Header".Status WHERE("Document Type" = FIELD("Document Type"), "No." = FIELD("Document No.")));
            Caption = 'Status';
            FieldClass = FlowField;
            Editable = false;
        }
        field(50151; "FIFO Unit Cost"; Decimal)
        {
            Caption = 'FIFO Unit Cost';
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(50152; "Comment"; Text[1000])
        {
            Caption = 'Comment';
            Editable = true;
        }
    }
}
