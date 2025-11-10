pageextension 50161 "NGT_SalesOrderList" extends "Sales Order List"
{
    layout
    {
        addafter("Document Date")
        {
            field("Shipment Date63881"; Rec."Shipment Date")
            {
                ApplicationArea = All;
            }
            field("Promised Delivery Date57040"; Rec."Promised Delivery Date")
            {
                ApplicationArea = All;
            }
        }


    }
    actions
    {
        modify(Release)
        {
            Visible = false;
        }

    }
}
