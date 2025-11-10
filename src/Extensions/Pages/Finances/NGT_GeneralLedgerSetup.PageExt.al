pageextension 50140 "GeneralLedgerSetupExt" extends "General Ledger Setup"
{
    layout
    {
        addafter(Application)
        {
            group("Local Functionalities")
            {
                Caption = 'Local Functionalities';

                group("Cambodia Localization")
                {
                    Caption = 'Cambodia Local Functionality';

                    field("Enable WHT"; Rec."Enable WHT")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies whether your company uses withholding tax (WHT).';
                        Caption = 'Use Withholding Tax';
                    }

                    field("Enable PLT"; Rec."Enable PLT")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies whether to enable the Prepaid Lump-sum Tax (PLT) functionality.';
                        Caption = 'Use PLT';
                    }

                    field("Enable Profit Tax"; Rec."Enable Profit Tax")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies whether to enable the Profit Tax on Income (PTOI) functionality.';
                        Caption = 'Use Profit Tax';
                    }
                    // New field for Minimum Posting Threshold
                    field("Allow Small Amount Posting"; Rec."Allow Small Amount Posting")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Enable this to allow posting of small amounts below the posting threshold.';
                    }
                }
            }
        }
    }
}