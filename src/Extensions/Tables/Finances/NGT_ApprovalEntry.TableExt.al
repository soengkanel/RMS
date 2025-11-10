tableextension 50157 "NGT_ApprovalEntry" extends "Approval Entry"
{
    fields
    {
        field(50150; NG_AvailableCreditLimitLCY; Decimal)
        {
            Caption = 'Available Credit Limit (No Open SO)';
            DataClassification = CustomerContent;
        }
        field(50151; NG_CreditLimitBeforeApproval; Decimal)
        {
            Caption = 'Credit Limit Before Approval (LCY)';
            DataClassification = CustomerContent;
        }
        field(50152; NG_CreditLimitAfterApproval; Decimal)
        {
            Caption = 'Credit Limit After Approval (LCY)';
            DataClassification = CustomerContent;
        }
    }
}
