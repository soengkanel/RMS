pageextension 50152 "SalesOrderArchiveSubform" extends "Sales Order Archive Subform"
{
    layout
    {
        addlast(Control1)
        {
            field("FIFO Unit Cost"; Rec."FIFO Unit Cost")
            {
                ApplicationArea = all;
                DecimalPlaces = 0 : 5;
                Visible = true;
            }
        }
    }
}