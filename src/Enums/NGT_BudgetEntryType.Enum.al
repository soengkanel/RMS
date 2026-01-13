/// <summary>
/// Defines the type of budget entry for tracking budget consumption stages.
/// </summary>
enum 64102 NGT_BudgetEntryType
{
    Extensible = true;
    Caption = 'Budget Entry Type';

    value(0; PreEncumbrance)
    {
        Caption = 'Pre-Encumbrance';
    }
    value(1; Encumbrance)
    {
        Caption = 'Encumbrance';
    }
    value(2; Adjustment)
    {
        Caption = 'Adjustment';
    }
    value(3; Consumption)
    {
        Caption = 'Consumption';
    }
}
