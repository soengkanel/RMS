pageextension 50177 "NGT_RequestsToApprove" extends "Requests to Approve"
{
    layout
    {
        addafter(Status)
        {
            field(NG_CreditLimitBeforeApproval; Rec.NG_CreditLimitBeforeApproval)
            {
                ToolTip = 'Specifies the credit limit (in LCY) of customer before approval';
                ApplicationArea = All;
            }
            field(NG_CreditLimitAfterApproval; Rec.NG_CreditLimitAfterApproval)
            {
                ToolTip = 'Specifies the credit limit (in LCY) of customer after approval';
                ApplicationArea = All;
            }
        }
    }
}
