/// <summary>
/// Extends G/L Account Card with budget control fields.
/// Allows excluding specific accounts from budget validation.
/// </summary>
pageextension 64510 NGT_GLAccountCardExt extends "G/L Account Card"
{
    layout
    {
        addafter(Blocked)
        {
            group(NGTBudgetControl)
            {
                Caption = 'Budget Control';

                field("NGT Disable Budget Check"; Rec."NGT Disable Budget Check")
                {
                    ApplicationArea = All;
                    Caption = 'Disable Budget Check';
                    ToolTip = 'When enabled, this account is excluded from all budget validations. Use for accounts like Salaries that should not be budget-controlled.';
                }
                field("NGT Budget Check Disabled By"; Rec."NGT Budget Check Disabled By")
                {
                    ApplicationArea = All;
                    Caption = 'Disabled By';
                    ToolTip = 'Shows who disabled the budget check for this account.';
                    Visible = Rec."NGT Disable Budget Check";
                }
                field("NGT Budget Check Disabled Date"; Rec."NGT Budget Check Disabled Date")
                {
                    ApplicationArea = All;
                    Caption = 'Disabled Date';
                    ToolTip = 'Shows when the budget check was disabled for this account.';
                    Visible = Rec."NGT Disable Budget Check";
                }
            }
        }
    }
}
