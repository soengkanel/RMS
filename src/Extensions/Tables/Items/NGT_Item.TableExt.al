tableextension 50145 "NGT_Item" extends Item
{
    fields
    {
        // Add changes to table fields here
        field(50140; "WHT Product Posting Group"; Code[20])
        {
            Caption = 'WHT Product Posting Group';
            TableRelation = "WHT Product Posting Group";
        }
        field(50141; "PLT Product Posting Group"; Code[20])
        {
            Caption = 'PLT Product Posting Group';
            TableRelation = "PLT Posting Setup";
        }
        field(50150; "Shipped Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = - Sum("Item Ledger Entry"."Quantity" WHERE("Document Type" = FILTER('Sales Shipment|Sales Invoice'), "Item No." = FIELD("No."), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Location Code" = FIELD("Location Filter"), "Drop Shipment" = FIELD("Drop Shipment Filter"), "Variant Code" = FIELD("Variant Filter"), "Posting Date" = FIELD("Date Filter")));
            Editable = false;
        }
        field(50151; "Returned Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Item Ledger Entry"."Quantity" WHERE("Document Type" = FILTER('Sales Return Receipt|Sales Credit Memo'), "Item No." = FIELD("No."), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Location Code" = FIELD("Location Filter"), "Drop Shipment" = FIELD("Drop Shipment Filter"), "Variant Code" = FIELD("Variant Filter"), "Posting Date" = FIELD("Date Filter")));
            Editable = false;
        }
        field(50152; "Received Qty."; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Item Ledger Entry"."Quantity" WHERE("Document Type" = FILTER('Purchase Receipt|Purchase Invoice'), "Item No." = FIELD("No."), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Location Code" = FIELD("Location Filter"), "Drop Shipment" = FIELD("Drop Shipment Filter"), "Variant Code" = FIELD("Variant Filter"), "Posting Date" = FIELD("Date Filter")));
            Editable = false;
        }
    }
}