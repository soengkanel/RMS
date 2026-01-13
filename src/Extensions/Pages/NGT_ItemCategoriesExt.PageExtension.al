/// <summary>
/// Extends Item Categories list to show Expense Category status.
/// </summary>
pageextension 64513 NGT_ItemCategoriesExt extends "Item Categories"
{
    layout
    {
        addafter(Description)
        {
            field("NGT Expense Category"; Rec."NGT Expense Category")
            {
                ApplicationArea = All;
                Caption = 'Expense Category';
                ToolTip = 'When enabled, budget validation for items in this category uses the Inventory Adjustment account.';
            }
        }
    }
}
