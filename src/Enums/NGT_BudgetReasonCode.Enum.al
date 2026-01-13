/// <summary>
/// Enum for Budget Entry Reason Codes.
/// Identifies the origin of G/L Budget entries.
/// </summary>
enum 64105 NGT_BudgetReasonCode
{
    Extensible = true;
    Caption = 'Budget Reason Code';

    value(0; " ")
    {
        Caption = ' ';
    }
    value(1; "Initial Import")
    {
        Caption = 'Initial Import';
    }
    value(2; Transfer)
    {
        Caption = 'Transfer';
    }
    value(3; Revision)
    {
        Caption = 'Revision';
    }
    value(4; "Carry Forward")
    {
        Caption = 'Carry Forward';
    }
}
