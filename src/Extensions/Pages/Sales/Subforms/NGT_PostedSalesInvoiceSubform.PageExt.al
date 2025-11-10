pageextension 50186 NGT_PostedSalesInvoiceSubform extends "Posted Sales Invoice Subform"
{
    layout
    {
        addafter("Line Amount")
        {
            field("Tax Amount"; rec."Tax Amount")
            {
                ApplicationArea = all;
            }
        }
        addafter("Tax Amount")
        {
            field("FIFO Unit Cost"; Rec."FIFO Unit Cost")
            {
                ApplicationArea = all;
                DecimalPlaces = 0 : 5;
            }
        }
        addafter(Description)
        {
            field(Comment; Rec.Comment)
            {
                ApplicationArea = all;
                Editable = true;
            }
        }
    }
    /* trigger OnOpenPage()
    var
        SalesReceiveSetup: Record "Sales & Receivables Setup";
    begin
        SalesReceiveSetup.Get();
        Rec."Tax Amount" := Rec."Line Amount" * SalesReceiveSetup."Tax stamp %" / 100;
        Rec.Modify(false);
    end; */


    var
        myInt: Integer;
}