/// <summary>
/// Extends Item Category Card with Expense Category toggle.
/// Allows redirecting budget validation to Inventory Adjustment account.
/// </summary>
pageextension 64512 NGT_ItemCategoryCardExt extends "Item Category Card"
{
    layout
    {
        addafter(Description)
        {
            group(NGTBudgetControl)
            {
                Caption = 'Budget Control';

                field("NGT Expense Category"; Rec."NGT Expense Category")
                {
                    ApplicationArea = All;
                    Caption = 'Expense Category';
                    ToolTip = 'When enabled, budget validation for items in this category uses the Inventory Adjustment account instead of the standard purchase account.';
                }
                field("NGT Budget G/L Account"; Rec."NGT Budget G/L Account")
                {
                    ApplicationArea = All;
                    Caption = 'Budget G/L Account Override';
                    ToolTip = 'Optionally specify a specific G/L Account to use for budget validation instead of deriving from posting setup.';
                    Visible = Rec."NGT Expense Category";
                }
            }
        }
    }
}
