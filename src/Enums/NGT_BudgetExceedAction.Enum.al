/// <summary>
/// Defines the action to take when budget is exceeded during posting.
/// </summary>
enum 64101 NGT_BudgetExceedAction
{
    Extensible = true;
    Caption = 'Budget Exceed Action';

    value(0; Error)
    {
        Caption = 'Error';
    }
    value(1; Warning)
    {
        Caption = 'Warning';
    }
}
