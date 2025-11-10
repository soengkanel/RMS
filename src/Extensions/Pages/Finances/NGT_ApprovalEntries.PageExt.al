pageextension 50175 "NGT_ApprovalEntries" extends "Approval Entries"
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
            field(Amount; Rec.Amount)
            {
                ToolTip = 'Specifies the total amount (excl. VAT) on the document awaiting approval.';
                ApplicationArea = Suite;
            }
            field(NGC_AmmountLCY; Rec."Amount (LCY)")
            {
                ApplicationArea = Suite;
                ToolTip = 'Specifies the total amount (excl. VAT) on the document awaiting approval. The amount is stated in the local currency.';
            }
            field(NGC_CurrencyCode; Rec."Currency Code")
            {
                ApplicationArea = Suite;
                ToolTip = 'Specifies the code of the currency of the amounts on the sales or purchase lines.';
            }
        }
        modify("Available Credit Limit (LCY)")
        {
            Visible = false;
        }
    }
}
