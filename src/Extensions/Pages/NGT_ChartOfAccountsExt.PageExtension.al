/// <summary>
/// Extends Chart of Accounts page to show budget control status.
/// </summary>
pageextension 64511 NGT_ChartOfAccountsExt extends "Chart of Accounts"
{
    layout
    {
        addafter("Direct Posting")
        {
            field("NGT Disable Budget Check"; Rec."NGT Disable Budget Check")
            {
                ApplicationArea = All;
                Caption = 'Disable Budget Check';
                ToolTip = 'When enabled, this account is excluded from all budget validations.';
            }
        }
    }
}
