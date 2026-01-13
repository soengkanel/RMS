/// <summary>
/// Defines the transfer restriction types for budget journal templates.
/// Controls what kind of transfers are allowed within a template.
/// </summary>
enum 64107 NGT_TransferRestriction
{
    Extensible = true;
    Caption = 'Transfer Restriction';

    value(0; None)
    {
        Caption = 'None';
    }
    value(1; "Different G/L Accounts Only")
    {
        Caption = 'Different G/L Accounts Only';
    }
    value(2; "Same G/L Different Dimensions")
    {
        Caption = 'Same G/L - Different Dimensions';
    }
}
