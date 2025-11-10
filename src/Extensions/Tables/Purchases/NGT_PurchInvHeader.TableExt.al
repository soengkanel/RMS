tableextension 50148 "NGT_PurchInvHeader" extends "Purch. Inv. Header"
{
    fields
    {
        field(50000; "Price Including WHT"; Boolean)
        {
            Caption = 'Price Including WHT';
            DataClassification = ToBeClassified;
        }
        field(50001; "WHT Business Posting Group"; Text[250])
        {
            Caption = 'WHT Business Posting Group';
            DataClassification = ToBeClassified;
        }
        field(50002; "NameKH"; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50003; "AddressKH"; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }
        // // Add changes to table fields here
        field(50151; "Payment Date"; Date)
        {
            Caption = 'Payment Date';
            DataClassification = CustomerContent;
        }
        field(50150; "Vendor Invoice Date"; Date)
        {
            Caption = 'Vendor Invoice Date';
            DataClassification = CustomerContent;
        }

        field(50100; "Total Amount Incl. VAT"; Decimal)
        {
            Caption = 'Total Amount Incl. VAT';
            FieldClass = FlowField;
            CalcFormula = sum("Purch. Inv. Line"."Amount Including VAT" where("Document No." = field("No.")));
            Editable = false;
        }

    }
}