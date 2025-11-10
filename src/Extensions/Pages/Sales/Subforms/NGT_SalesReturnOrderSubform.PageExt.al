pageextension 50158 "NGT_SalesReturnOrderSubform" extends "Sales Return Order Subform"
{
    layout
    {
        // Add changes to page layout here
        modify("Return Reason Code")
        {
            ShowMandatory = true;
            Style = Strong;
            Importance = Promoted;
            Visible = true;
        }
        addafter("Unit Price")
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
    var
        myInt: Integer;
}
