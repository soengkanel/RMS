pageextension 50176 "NGT_ApprovalRequestEntries" extends "Approval Request Entries"
{
    layout
    {
        addafter("Available Credit Limit (LCY)")
        {
            field(NG_AvailableCreditLimitLCY; Rec.NG_AvailableCreditLimitLCY)
            {
                ApplicationArea = Suite;
                ToolTip = 'Specifies the remaining credit (in LCY) that exists for the customer.';
            }
            field(NG_CreditLimitBeforeApproval; Rec.NG_CreditLimitBeforeApproval)
            {
                ToolTip = 'Specifies the credit limit (in LCY) of customer before approval';
                ApplicationArea = Suite;
            }
            field(NG_CreditLimitAfterApproval; Rec.NG_CreditLimitAfterApproval)
            {
                ToolTip = 'Specifies the credit limit (in LCY) of customer after approval';
                ApplicationArea = Suite;
            }
        }
        modify("Available Credit Limit (LCY)")
        {
            Visible = false;
        }
    }
}
