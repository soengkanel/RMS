tableextension 50001 ItemExt extends "Item"
{
    fields
    {
        field(50000; "Sales Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = -Sum("Value Entry"."Invoiced Quantity" WHERE("Document Type"=FILTER('Sales Invoice'), "Item No."=FIELD("No."), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Posting Date"=FIELD("Date Filter")));
            Editable = false;
        }
        field(50001; "Returned Qty. 2"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Value Entry"."Invoiced Quantity" WHERE("Document Type"=FILTER('Sales Credit Memo'), "Item No."=FIELD("No."), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Posting Date"=FIELD("Date Filter")));
            Editable = false;
        }
        field(50002; "Purchase Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Value Entry"."Invoiced Quantity" WHERE("Item Ledger Entry Type"=FILTER('Purchase'), "Document Type"=FILTER(<>''), "Item No."=FIELD("No."), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Posting Date"=FIELD("Date Filter")));
            Editable = false;
        }
        field(50003; "Item Jnl. Sales Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Value Entry"."Invoiced Quantity" WHERE("Item Ledger Entry Type"=FILTER('Sale'), "Document Type"=FILTER(''), "Item No."=FIELD("No."), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Posting Date"=FIELD("Date Filter")));
            Editable = false;
        }
        field(50004; "Item Jnl. Purch. Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Value Entry"."Invoiced Quantity" WHERE("Item Ledger Entry Type"=FILTER('Purchase'), "Document Type"=FILTER(''), "Item No."=FIELD("No."), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Posting Date"=FIELD("Date Filter")));
            Editable = false;
        }
    }
/*keys
    {
        key("Sales Report Column"; "Sales Report Column")
        {

        }
    }*/
}
