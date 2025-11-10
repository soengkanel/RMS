tableextension 50140 "GeneralLedgerSetupExt" extends "General Ledger Setup"
{
    fields
    {
        field(50140; "Enable WHT"; Boolean)
        {
            Caption = 'Enable WHT';
        }
        field(50141; "Enable PLT"; Boolean)
        {
            Caption = 'Enable PLT';
        }
        field(50142; "Enable Profit Tax"; Boolean)
        {
            Caption = 'Enable Profit Tax';
        }
        field(50042; "Manual Sales WHT Calc."; Boolean)
        {
            Caption = 'Manual Sales WHT Calc.';
        }
        field(50044; "Enable Tax Invoices"; Boolean)
        {
            Caption = 'Enable Tax Invoices';
        }
        field(50046; "Round Amount for WHT Calc"; Boolean)
        {
            Caption = 'Round Amount for WHT Calc';
        }
        field(50047; "Min. WHT Calc only on Inv. Amt"; Boolean)
        {
            Caption = 'Min. WHT Calc only on Inv. Amt';
        }

        // 🆕 PTOI enhancement fields

        field(50151; "Allow Small Amount Posting"; Boolean)
        {
            Caption = 'Allow Small Amount Posting even less than the Amount Rounding Precision';
            DataClassification = ToBeClassified;
            ToolTip = 'Enable this to allow posting even less than the Amount Rounding Precision';
        }

    }

}
