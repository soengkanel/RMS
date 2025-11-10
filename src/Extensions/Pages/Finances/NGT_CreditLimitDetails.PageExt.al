pageextension 50181 NGT_CreditLimitDetails extends "Credit Limit Details"
{
    layout
    {
        addafter(OutstandingAmtLCY)
        {
            field(NG_OutstandingOrdersLCY; Rec.NG_OutstandingOrdersLCY)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Outstanding Amt. (LCY)';
                Editable = false;
                ToolTip = 'Specifies the amount on sales to the customer that remains to be shipped. The amount is calculated as Amount x Outstanding Quantity / Quantity.';
            }
        }
        modify(OutstandingAmtLCY)
        {
            Visible = false;
        }
    }
}
