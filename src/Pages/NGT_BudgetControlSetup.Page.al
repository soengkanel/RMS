/// <summary>
/// Setup page for Budget Control configuration.
/// Single-record card page for managing budget control settings.
/// </summary>
page 64307 NGT_BudgetControlSetup
{
    Caption = 'Budget Control Setup';
    PageType = Card;
    SourceTable = NGT_BudgetControlSetup;
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                group(GeneralLeft)
                {
                    ShowCaption = false;

                    field("Enable Budget Control"; Rec."Enable Budget Control")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control is enabled.';
                    }
                    field("Ignore Dimension For Budget"; Rec."Ignore Dimension For Budget")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether to ignore dimensions when checking budget.';
                    }
                    field("Budget Control Interval"; Rec."Budget Control Interval")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the budget period interval (Monthly, Quarterly, Yearly).';
                    }
                }
                group(GeneralRight)
                {
                    ShowCaption = false;

                    field("Budget Failure Severity"; Rec."Budget Failure Severity")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the action when budget is exceeded (Error or Warning).';
                    }
                    field("Budget Carry Forward"; Rec."Budget Carry Forward")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether to carry forward unused budget from previous periods.';
                    }
                    field("G/L Budget Name"; Rec."G/L Budget Name")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the G/L Budget to use for budget control.';
                    }
                }
            }
            group(Dimensions)
            {
                Caption = 'Dimensions';
                Enabled = not Rec."Ignore Dimension For Budget";

                group(DimensionsLeft)
                {
                    ShowCaption = false;

                    field("Budget Control Dim 1"; Rec."Budget Control Dim 1")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the first dimension for budget control.';
                    }
                    field("Budget Control Dim 2"; Rec."Budget Control Dim 2")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the second dimension for budget control.';
                    }
                    field("Budget Control Dim 3"; Rec."Budget Control Dim 3")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the third dimension for budget control.';
                    }
                }
                group(DimensionsRight)
                {
                    ShowCaption = false;

                    field("Budget Control Dim 4"; Rec."Budget Control Dim 4")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the fourth dimension for budget control.';
                    }
                    field("Budget Control Dim 5"; Rec."Budget Control Dim 5")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the fifth dimension for budget control.';
                    }
                    field("Budget Control Dim 6"; Rec."Budget Control Dim 6")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the sixth dimension for budget control.';
                    }
                }
            }
            group(Controls)
            {
                Caption = 'Document Controls';

                group(ControlsLeft)
                {
                    ShowCaption = false;

                    field("Control Purchase Quote"; Rec."Control Purchase Quote")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to purchase quotes.';
                    }
                    field("Control Purchase Invoice"; Rec."Control Purchase Invoice")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to purchase invoices.';
                    }
                    field("Control Purchase Credit Memo"; Rec."Control Purchase Credit Memo")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to purchase credit memos.';
                    }
                    field("Control Purchase Return Order"; Rec."Control Purchase Return Order")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to purchase return orders.';
                    }
                }
                group(ControlsRight)
                {
                    ShowCaption = false;

                    field("Control G/L Journal"; Rec."Control G/L Journal")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to G/L journal entries.';
                    }
                    field("Track Pre-Encumbrance"; Rec."Track Pre-Encumbrance")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether to track pre-encumbrance amounts from requisitions.';
                    }
                    field("Control Purchase Requisition"; Rec."Control Purchase Requisition")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether budget control applies to purchase requisitions.';
                        Enabled = Rec."Track Pre-Encumbrance";
                    }
                    field("Purch. Control Effective From"; Rec."Purch. Control Effective From")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the date from which purchase document budget control is effective.';
                    }
                    field("Auto Budget Code Selection"; Rec."Auto Budget Code Selection")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether to automatically select the budget code based on posting date.';
                    }
                }
            }
            group(EnforceRestrictions)
            {
                Caption = 'Enforce Restrictions';

                field("Ensure Budget Entries Sync"; Rec."Ensure Budget Entries Sync")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether to ensure item budget entries are synchronized.';
                }
            }
            group(Reporting)
            {
                Caption = 'Reporting';

                field("Report Carry Forward"; Rec."Report Carry Forward")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether to include carry forward amounts in budget reports.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(OpenDashboard)
            {
                Caption = 'Budget Dashboard';
                ToolTip = 'Open the budget statistics dashboard.';
                ApplicationArea = All;
                Image = Statistics;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = page NGT_BudgetStatisticsDashboard;
            }
            action(OpenValidationLog)
            {
                Caption = 'Validation Log';
                ToolTip = 'View the budget validation log.';
                ApplicationArea = All;
                Image = Log;
                RunObject = page NGT_BudgetValidationLog;
            }
            action(OpenCommitmentEntries)
            {
                Caption = 'Commitment Entries';
                ToolTip = 'View budget commitment entries.';
                ApplicationArea = All;
                Image = EntriesList;
                RunObject = page NGT_BudgetCommitmentEntries;
            }
            action(BatchRules)
            {
                Caption = 'Journal Batch Rules';
                ToolTip = 'Configure batch rules for budget journals.';
                ApplicationArea = All;
                Image = SetupList;
                RunObject = page NGT_BudgetJnlBatchRules;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert(true);
        end;
    end;
}
