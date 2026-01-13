/// <summary>
/// Defines the result of a budget validation check.
/// </summary>
enum 64103 NGT_BudgetValidationResult
{
    Extensible = false;
    Caption = 'Budget Validation Result';

    value(0; Passed)
    {
        Caption = 'Passed';
    }
    value(1; Failed)
    {
        Caption = 'Failed';
    }
    value(2; Warning)
    {
        Caption = 'Warning';
    }
    value(3; Skipped)
    {
        Caption = 'Skipped';
    }
}
