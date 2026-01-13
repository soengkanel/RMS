/// <summary>
/// Defines the budget interval periods for budget control calculations.
/// </summary>
enum 64100 NGT_BudgetInterval
{
    Extensible = true;
    Caption = 'Budget Interval';

    value(0; Monthly)
    {
        Caption = 'Monthly';
    }
    value(1; Quarterly)
    {
        Caption = 'Quarterly';
    }
    value(2; Yearly)
    {
        Caption = 'Yearly';
    }
}
