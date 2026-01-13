/// <summary>
/// List page for viewing budget validation log entries.
/// Provides audit trail of all budget validations performed.
/// </summary>
page 64306 NGT_BudgetValidationLog
{
    Caption = 'Budget Validation Log';
    PageType = List;
    SourceTable = NGT_BudgetValidationLog;
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(LogEntries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number.';
                }
                field("Validation DateTime"; Rec."Validation DateTime")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the validation occurred.';
                }
                field("Source Type"; Rec."Source Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the source type of the validation.';
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document type.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document number.';
                }
                field("Document Line No."; Rec."Document Line No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document line number.';
                }
                field("G/L Account No."; Rec."G/L Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the G/L account.';
                }
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 1 code.';
                    Visible = ShowGlobalDim1;
                }
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 2 code.';
                    Visible = ShowGlobalDim2;
                }
                field("Requested Amount"; Rec."Requested Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the requested amount.';
                }
                field("Allocated Amount"; Rec."Allocated Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the allocated budget.';
                }
                field("Available Amount"; Rec."Available Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the available budget.';
                    StyleExpr = AvailableStyle;
                }
                field("Validation Result"; Rec."Validation Result")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the validation result.';
                    StyleExpr = ResultStyle;
                }
                field("Validation Message"; Rec."Validation Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the validation message.';
                }
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user who triggered the validation.';
                }
                field("Period Start"; Rec."Period Start")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the budget period start date.';
                    Visible = false;
                }
                field("Period End"; Rec."Period End")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the budget period end date.';
                    Visible = false;
                }
                field("Pre-Encumbrance Amount"; Rec."Pre-Encumbrance Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the pre-encumbrance amount at validation time.';
                    Visible = false;
                }
                field("Encumbrance Amount"; Rec."Encumbrance Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the encumbrance amount at validation time.';
                    Visible = false;
                }
                field("Consumed Amount"; Rec."Consumed Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the consumed amount at validation time.';
                    Visible = false;
                }
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowDocument)
            {
                Caption = 'Show Document';
                ToolTip = 'Show the source document.';
                ApplicationArea = All;
                Image = Document;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    ShowSourceDocument();
                end;
            }
        }
        area(Reporting)
        {
            action(ExportToExcel)
            {
                Caption = 'Export to Excel';
                ToolTip = 'Export the validation log to Excel.';
                ApplicationArea = All;
                Image = ExportToExcel;
                Promoted = true;
                PromotedCategory = Report;

                trigger OnAction()
                begin
                    ExportLogData();
                end;
            }
        }
        area(Navigation)
        {
            action(GLAccount)
            {
                Caption = 'G/L Account';
                ToolTip = 'View the G/L Account.';
                ApplicationArea = All;
                Image = ChartOfAccounts;

                trigger OnAction()
                var
                    GLAccount: Record "G/L Account";
                begin
                    if GLAccount.Get(Rec."G/L Account No.") then
                        Page.Run(Page::"G/L Account Card", GLAccount);
                end;
            }
            action(CommitmentEntries)
            {
                Caption = 'Commitment Entries';
                ToolTip = 'View related commitment entries.';
                ApplicationArea = All;
                Image = EntriesList;

                trigger OnAction()
                begin
                    ShowCommitmentEntries();
                end;
            }
        }
    }

    var
        ShowGlobalDim1: Boolean;
        ShowGlobalDim2: Boolean;
        ResultStyle: Text;
        AvailableStyle: Text;

    trigger OnOpenPage()
    begin
        SetDimensionVisibility();
        Rec.SetCurrentKey("Validation DateTime");
        Rec.Ascending(false);
    end;

    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    #region Display Helpers

    local procedure SetDimensionVisibility()
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        GeneralLedgerSetup.Get();
        ShowGlobalDim1 := GeneralLedgerSetup."Global Dimension 1 Code" <> '';
        ShowGlobalDim2 := GeneralLedgerSetup."Global Dimension 2 Code" <> '';
    end;

    local procedure SetStyles()
    begin
        // Result style
        case Rec."Validation Result" of
            Rec."Validation Result"::Passed:
                ResultStyle := 'Favorable';
            Rec."Validation Result"::Failed:
                ResultStyle := 'Unfavorable';
            Rec."Validation Result"::Warning:
                ResultStyle := 'Attention';
            Rec."Validation Result"::Skipped:
                ResultStyle := 'Subordinate';
        end;

        // Available style
        if Rec."Available Amount" >= 0 then
            AvailableStyle := 'Favorable'
        else
            AvailableStyle := 'Unfavorable';
    end;

    #endregion

    #region Navigation

    local procedure ShowSourceDocument()
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        case Rec."Source Type" of
            Rec."Source Type"::"Purchase Document":
                begin
                    if PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
                        case PurchaseHeader."Document Type" of
                            PurchaseHeader."Document Type"::Order:
                                Page.Run(Page::"Purchase Order", PurchaseHeader);
                            PurchaseHeader."Document Type"::Invoice:
                                Page.Run(Page::"Purchase Invoice", PurchaseHeader);
                        end;
                end;
        end;
    end;

    local procedure ShowCommitmentEntries()
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
    begin
        BudgetCommitmentEntry.SetRange("G/L Account No.", Rec."G/L Account No.");

        if Rec."Period Start" <> 0D then
            BudgetCommitmentEntry.SetRange("Posting Date", Rec."Period Start", Rec."Period End");

        Page.Run(Page::NGT_BudgetCommitmentEntries, BudgetCommitmentEntry);
    end;

    #endregion

    #region Export

    local procedure ExportLogData()
    begin
        Message('Export functionality will generate an Excel file with the validation log entries.');
    end;

    #endregion
}
