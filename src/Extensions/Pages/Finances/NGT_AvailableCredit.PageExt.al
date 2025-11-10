pageextension 50174 "NGT_AvailableCredit" extends "Available Credit"
{
    layout
    {
        addafter("Outstanding Orders (LCY)")
        {
            field(NG_OutstandingOrdersLCY; Rec.NG_OutstandingOrdersLCY)
            {
                ApplicationArea = Suite;
                ToolTip = 'Specifies your expected sales income from the customer in LCY based on ongoing sales orders.';
            }
        }
        addafter(GetTotalAmountLCYUI)
        {
            field(NG_TotalLCY; Rec.GetTotalAmountLCYUI - Rec."Outstanding Orders (LCY)" + Rec.NG_OutstandingOrdersLCY)
            {
                ApplicationArea = Suite;
                Caption = 'Total (No Open SO)';
                ToolTip = 'Specifies the payment amount that you owe the vendor for completed purchases plus purchases that are still ongoing.';
            }
        }
        addafter(CalcAvailableCreditUI)
        {
            field(NG_AvailableCredit; Rec.CalcAvailableCreditNoOpenSO)
            {
                ApplicationArea = Suite;
                Caption = 'Available Credit (No Open SO)';
                ToolTip = 'Specifies a customer''s available credit. If the available credit is 0 and the customer''s credit limit is also 0, then the customer has unlimited credit because no credit limit has been defined.';
            }
        }
        modify("Outstanding Orders (LCY)")
        {
            Visible = false;
        }
        modify(GetTotalAmountLCYUI)
        {
            Visible = false;
        }
        modify(CalcAvailableCreditUI)
        {
            Visible = false;
        }
    }
}
