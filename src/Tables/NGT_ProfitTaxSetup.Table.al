table 50147 "Profit Tax Setup"
{
    Caption = 'Profit Tax Setup';

    fields
    {
        field(1; "PROFIT TAX"; Text[20])
        {
            Caption = 'Profit Tax';
        }
        field(2; "Payable Profit Tax Account"; Code[20])
        {
            Caption = 'Payable Profit Tax Account';
            TableRelation = "G/L Account" WHERE("Account Type" = filter('Posting'));
            // Allows only liability accounts
        }
        field(3; "Expense Profit Tax Account"; Code[20])
        {
            Caption = 'Expense Profit Tax Account';
            TableRelation = "G/L Account" WHERE("Account Type" = filter('Posting'));
            // Allows only expense accounts
        }
        field(4; "ProfitTaxRate"; Decimal)
        {
            Caption = 'Profit Tax Rate (%)';
            // No TableRelation needed for Decimal type
        }
    }

    keys
    {
        key(Key1; "PROFIT TAX")
        {
            Clustered = true;
        }
    }
}
