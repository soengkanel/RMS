/// <summary>
/// Defines the types of budget journal templates.
/// </summary>
enum 64106 NGT_BudgetJournalType
{
    Extensible = true;
    Caption = 'Budget Journal Type';

    value(0; Transfer)
    {
        Caption = 'Transfer';
    }
    value(1; Revision)
    {
        Caption = 'Revision';
    }
}
