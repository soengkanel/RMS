pageextension 50172 "NGT_CustomerStatisticsFactbox" extends "Customer Statistics FactBox"
{
    layout
    {
        addafter("Outstanding Orders (LCY)")
        {
            field(NG_OutstandingOrdersLCY; Rec.NG_OutstandingOrdersLCY)
            {
                ApplicationArea = Basic, Suite;
                ToolTip = 'Specifies your expected sales income from the customer in LCY based on ongoing sales orders.';
            }
        }
        addafter("Total (LCY)")
        {
            field(NG_TotalLCY; Rec.GetTotalAmountLCYUI - Rec."Outstanding Orders (LCY)" + Rec.NG_OutstandingOrdersLCY)
            {
                AccessByPermission = TableData "Sales Line" = R;
                ApplicationArea = Basic, Suite;
                Caption = 'Total (No Open SO)';
                Importance = Promoted;
                Style = Strong;
                StyleExpr = TRUE;
                ToolTip = 'Specifies the payment amount that the customer owes for completed sales plus sales that are still ongoing.';
            }
        }
        modify("Outstanding Orders (LCY)")
        {
            Visible = false;
        }
        modify("Total (LCY)")
        {
            Visible = false;
        }
    }
}
