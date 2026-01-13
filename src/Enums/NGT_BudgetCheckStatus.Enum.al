/// <summary>
/// Defines the budget check status for document lines.
/// </summary>
enum 64104 NGT_BudgetCheckStatus
{
    Extensible = false;
    Caption = 'Budget Check Status';

    value(0; " ")
    {
        Caption = ' ';
    }
    value(1; Pending)
    {
        Caption = 'Pending';
    }
    value(2; Passed)
    {
        Caption = 'Passed';
    }
    value(3; Warning)
    {
        Caption = 'Warning';
    }
    value(4; Failed)
    {
        Caption = 'Failed';
    }
    value(5; Skipped)
    {
        Caption = 'Skipped';
    }
}
