//Cloud logic Clone
page 50144 "WHT Entry"
{
    ApplicationArea = all;
    PageType = List;
    UsageCategory = Administration;
    Caption = 'WHT Entry';
    SourceTable = "WHT Entry";

    layout
    {
        area(content)
        {
            repeater(Control1500000)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field("Gen. Bus. Posting Group"; Rec."Gen. Bus. Posting Group")
                {
                }
                field("Gen. Prod. Posting Group"; Rec."Gen. Prod. Posting Group")
                {
                }
                field("Posting Date"; Rec."Posting Date")
                {
                }
                field("Document No."; Rec."Document No.")
                {
                }
                field("Document Type"; Rec."Document Type")
                {
                }
                field("Transaction Type"; Rec."Transaction Type")
                {
                }
                field(Base; Rec.Base)
                {
                }
                field(Amount; Rec.Amount)
                {
                }
                field("WHT Calculation Type"; Rec."WHT Calculation Type")
                {
                }
                field("Currency Code"; Rec."Currency Code")
                {
                }
                field("Bill-to/Pay-to No."; Rec."Bill-to/Pay-to No.")
                {
                }
                field("User ID"; Rec."User ID")
                {
                }
                field("Source Code"; Rec."Source Code")
                {
                }
                field("Reason Code"; Rec."Reason Code")
                {
                }
                field("Closed by Entry No."; Rec."Closed by Entry No.")
                {
                }
                field(Closed; Rec.Closed)
                {
                }
                field("Country/Region Code"; Rec."Country/Region Code")
                {
                }
                field("Transaction No."; Rec."Transaction No.")
                {
                }
                field("Unrealized Amount"; Rec."Unrealized Amount")
                {
                }
                field("Unrealized Base"; Rec."Unrealized Base")
                {
                }
                field("Remaining Unrealized Amount"; Rec."Remaining Unrealized Amount")
                {
                }
                field("Remaining Unrealized Base"; Rec."Remaining Unrealized Base")
                {
                }
                field("External Document No."; Rec."External Document No.")
                {
                }
                field("No. Series"; Rec."No. Series")
                {
                }
                field("Unrealized WHT Entry No."; Rec."Unrealized WHT Entry No.")
                {
                }
                field("WHT Bus. Posting Group"; Rec."WHT Bus. Posting Group")
                {
                }
                field("WHT Prod. Posting Group"; Rec."WHT Prod. Posting Group")
                {
                }
                field("Base (LCY)"; Rec."Base (LCY)")
                {
                }
                field("Amount (LCY)"; Rec."Amount (LCY)")
                {
                }
                field("Unrealized Amount (LCY)"; Rec."Unrealized Amount (LCY)")
                {
                }
                field("Unrealized Base (LCY)"; Rec."Unrealized Base (LCY)")
                {
                }
                field("WHT %"; Rec."WHT %")
                {
                }
                field("Rem Unrealized Amount (LCY)"; Rec."Rem Unrealized Amount (LCY)")
                {
                }
                field("Rem Unrealized Base (LCY)"; Rec."Rem Unrealized Base (LCY)")
                {
                }
                field("WHT Difference"; Rec."WHT Difference")
                {
                }
                field("Ship-to/Order Address Code"; Rec."Ship-to/Order Address Code")
                {
                }
                field("Document Date"; Rec."Document Date")
                {
                }
                field("Actual Vendor No."; Rec."Actual Vendor No.")
                {
                }
                field("WHT Certificate No."; Rec."WHT Certificate No.")
                {
                }
                field("Void Check"; Rec."Void Check")
                {
                }
                field("Original Document No."; Rec."Original Document No.")
                {
                }
                field("Void Payment Entry No."; Rec."Void Payment Entry No.")
                {
                }
                field("WHT Report Line No"; Rec."WHT Report Line No")
                {
                }
                field("WHT Report"; Rec."WHT Report")
                {
                }
            }
        }
    }
}