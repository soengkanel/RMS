pageextension 50145 "NGT_PurchaseInvoice" extends "Purchase Invoice"
{
    layout
    {
        addafter("Vendor Invoice No.")
        {
            field("Vendor Invoice Date"; Rec."Vendor Invoice Date")
            {
                ApplicationArea = All;
                ShowMandatory = true;
                ToolTip = 'After selecting a date for this field, the system will calculate the Due Date to be equal to Vendor Invoice Date + Payment Term';

                trigger OnValidate()
                var
                    paymentTerm: Record "Payment Terms";
                begin
                    //setting due date to be equal to Vendor's Invoice Date + payment term
                    //Message(Format(Rec."Payment Terms Code"));
                    if (Format(Rec."Payment Terms Code") <> '') then begin
                        paymentTerm.Get(Rec."Payment Terms Code");
                        //Message(Format(paymentTerm."Due Date Calculation"));
                        Rec."Due Date" := CalcDate(Format('<' + Format(paymentTerm."Due Date Calculation") + '>'), Rec."Vendor Invoice Date");
                    end
                    else
                        Error('Please Input Payment Terms Code');
                end;
            }
            field("Payment Date"; Rec."Payment Date")
            {
                ApplicationArea = All;
                Caption = 'Payment Date';
                ShowMandatory = true;
            }
        }
        addafter("Buy-from Vendor Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("Buy-from Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("On Hold")
        {
            field("Price Including WHT"; Rec."Price Including WHT")
            {
                ApplicationArea = All;
                Visible = false;
            }
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
        modify("Vendor Invoice No.")
        {
            ShowMandatory = true;
        }
    }
    var
        myInt: Integer;
}