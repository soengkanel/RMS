table 50146 "PLT Posting Setup"
{
    Caption = 'PLT Posting Setup';

    fields
    {
        field(2; "PLT Product Posting Group"; Code[20])
        {
            Caption = 'PLT Product Posting Group';
        }
        field(3; "PLT %"; Decimal)
        {
            Caption = 'PLT %';
        }
        field(4; "PLT Base Rate"; Decimal)
        {
            Caption = 'PLT Base Rate';
        }
        field(5; "Payable PLT Account Code"; Code[20])
        {
            Caption = 'Payable PLT Account Code';
            TableRelation = "G/L Account" WHERE("Account Type" = filter('Posting'));
        }
        field(6; "VAT Input Account"; Code[20])
        {
            Caption = 'VAT Input Account';
            TableRelation = "G/L Account" WHERE("Account Type" = filter('Posting'));
        }
        field(7; "PLT Expense Account Code"; Code[20])
        {
            Caption = 'PLT Expense Account Code';
            TableRelation = "G/L Account" WHERE("Account Type" = filter('Posting'));
        }
        field(8; "PLT Line Amount %"; Decimal)
        {
            Caption = 'PLT Line Amount %';
            DecimalPlaces = 0 : 3; // Minimum 0 decimals, maximum 3 decimals
        }
    }
    keys
    {
        key(Key1; "PLT Product Posting Group")
        {
        }
    }
}