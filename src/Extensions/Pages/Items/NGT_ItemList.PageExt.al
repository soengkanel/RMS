pageextension 50184 "NGT_ItemList" extends "Item List"
{
    layout
    {
        addafter(Type)
        {
            field("Qty. on Sales Order04340"; Rec."Qty. on Sales Order")
            {
                ApplicationArea = All;
            }
            field("Qty. on Purch. Order04242"; Rec."Qty. on Purch. Order")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addafter("Inventory Availability")
        {
            action("Inventory Movement Report")
            {
                ApplicationArea = All;
                Image = Report;
                Promoted = true;
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    Report.run(REPORT::NGT_InventoryMovementReport)
                end;
            }

            /*action("Inventory Movement Report")
            {
                ApplicationArea = All;
                Image = Report;
                Promoted = true;
                PromotedIsBig = true;
                Visible = true;

                trigger OnAction()
                begin
                    Report.run(REPORT::NGC_InventMovementReport)
                end;
            }*/
        }
    }
    var
        myInt: Integer;
}
