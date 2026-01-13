/// <summary>
/// Worksheet page for budget revision journal entries.
/// Allows users to increase or decrease budget allocations.
/// </summary>
page 64301 NGT_BudgetRevisionJournal
{
    Caption = 'Budget Revision Journal';
    PageType = Worksheet;
    SourceTable = NGT_BudgetRevisionJnlLine;
    ApplicationArea = All;
    UsageCategory = Tasks;
    DelayedInsert = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Caption = 'Template/Batch';

                field(CurrentTemplateName; CurrentTemplateName)
                {
                    Caption = 'Template Name';
                    ToolTip = 'Specifies the template name for the journal entries.';
                    ApplicationArea = All;
                    TableRelation = NGT_BudgetJournalTemplate.Name where(Type = const(Revision));

                    trigger OnValidate()
                    begin
                        CurrentBatchName := '';
                        SetBatchFilter();
                        CurrPage.Update(false);
                    end;
                }
                field(CurrentBatchName; CurrentBatchName)
                {
                    Caption = 'Batch Name';
                    ToolTip = 'Specifies the batch name for the journal entries.';
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetBatchFilter();
                        CurrPage.Update(false);
                    end;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        JnlBatch: Record NGT_BudgetJournalBatch;
                    begin
                        JnlBatch.SetRange("Journal Template Name", CurrentTemplateName);
                        if Page.RunModal(0, JnlBatch) = Action::LookupOK then begin
                            CurrentBatchName := JnlBatch.Name;
                            SetBatchFilter();
                            CurrPage.Update(false);
                        end;
                        exit(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the posting date for the revision.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document number.';
                }
                field("G/L Account No."; Rec."G/L Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the G/L account for the revision.';

                    trigger OnValidate()
                    begin
                        Rec.RefreshCurrentBudget();
                        CurrPage.Update(false);
                    end;
                }
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 1 code.';
                    Visible = GlobalDim1Visible;

                    trigger OnValidate()
                    begin
                        Rec.RefreshCurrentBudget();
                    end;
                }
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 2 code.';
                    Visible = GlobalDim2Visible;

                    trigger OnValidate()
                    begin
                        Rec.RefreshCurrentBudget();
                    end;
                }
                field("Revision Type"; Rec."Revision Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this is a budget increase or decrease.';
                }
                field("Absolute Amount"; Rec."Absolute Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the absolute amount of the revision.';
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the signed amount of the revision.';
                    StyleExpr = AmountStyle;
                }
                field("Reason Code"; Rec."Reason Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the reason code for the revision.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the revision.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the journal line.';
                    StyleExpr = StatusStyle;
                }
                field("Current Budget"; Rec."Current Budget")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the current budget amount.';
                }
                field("New Budget"; Rec."New Budget")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies what the new budget will be after posting.';
                    StyleExpr = NewBudgetStyle;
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
            action(Register)
            {
                Caption = 'Register';
                ToolTip = 'Register the approved journal lines to the G/L Budget.';
                ApplicationArea = All;
                Image = Registered;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::Approved;

                trigger OnAction()
                var
                    RevisionPostUtil: Codeunit NGT_BudgetRevisionPostUtil;
                begin
                    RevisionPostUtil.RegisterBatch(CurrentTemplateName, CurrentBatchName);
                    CurrPage.Update(false);
                end;
            }
            action(SendForApproval)
            {
                Caption = 'Send for Approval';
                ToolTip = 'Send selected lines for approval.';
                ApplicationArea = All;
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::Open;

                trigger OnAction()
                var
                    BudgetJnlApprovalMgmt: Codeunit NGT_BudgetJnlApprovalMgmt;
                begin
                    BudgetJnlApprovalMgmt.SendRevisionJnlLineForApproval(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(CancelApprovalRequest)
            {
                Caption = 'Cancel Approval Request';
                ToolTip = 'Cancel the pending approval request.';
                ApplicationArea = All;
                Image = CancelApprovalRequest;
                Enabled = Rec.Status = Rec.Status::"Pending Approval";

                trigger OnAction()
                var
                    BudgetJnlApprovalMgmt: Codeunit NGT_BudgetJnlApprovalMgmt;
                begin
                    BudgetJnlApprovalMgmt.CancelRevisionJnlApprovalRequest(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(Approve)
            {
                Caption = 'Approve';
                ToolTip = 'Approve the selected lines.';
                ApplicationArea = All;
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::"Pending Approval";

                trigger OnAction()
                var
                    BudgetJnlApprovalMgmt: Codeunit NGT_BudgetJnlApprovalMgmt;
                begin
                    BudgetJnlApprovalMgmt.ApproveRevisionJnlLine(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(Reject)
            {
                Caption = 'Reject';
                ToolTip = 'Reject the selected lines.';
                ApplicationArea = All;
                Image = Reject;
                Enabled = Rec.Status = Rec.Status::"Pending Approval";

                trigger OnAction()
                var
                    BudgetJnlApprovalMgmt: Codeunit NGT_BudgetJnlApprovalMgmt;
                begin
                    BudgetJnlApprovalMgmt.RejectRevisionJnlLine(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                Caption = 'Reopen';
                ToolTip = 'Reopen rejected lines.';
                ApplicationArea = All;
                Image = ReOpen;
                Enabled = (Rec.Status = Rec.Status::Rejected) or (Rec.Status = Rec.Status::"Pending Approval");

                trigger OnAction()
                begin
                    Rec.Reopen();
                    CurrPage.Update(false);
                end;
            }
            action(RefreshBudget)
            {
                Caption = 'Refresh Current Budget';
                ToolTip = 'Refresh the current budget amount.';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                begin
                    Rec.RefreshCurrentBudget();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(Templates)
            {
                Caption = 'Templates';
                ToolTip = 'View or edit journal templates.';
                ApplicationArea = All;
                Image = Setup;
                RunObject = page NGT_BudgetJnlTemplates;
            }
            action(Batches)
            {
                Caption = 'Batches';
                ToolTip = 'View or edit batches for current template.';
                ApplicationArea = All;
                Image = Journal;
                RunObject = page NGT_BudgetJnlBatches;
                RunPageLink = "Journal Template Name" = field("Journal Template Name");
            }
        }
    }

    var
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
        GlobalDim1Visible: Boolean;
        GlobalDim2Visible: Boolean;
        StatusStyle: Text;
        AmountStyle: Text;
        NewBudgetStyle: Text;

    trigger OnOpenPage()
    begin
        SetDimensionVisibility();
        if (CurrentTemplateName <> '') or (CurrentBatchName <> '') then
            SetBatchFilter();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Journal Template Name" := CurrentTemplateName;
        Rec."Batch Name" := CurrentBatchName;
        Rec."Posting Date" := WorkDate();
    end;

    trigger OnAfterGetRecord()
    begin
        SetStatusStyle();
        SetAmountStyle();
        SetNewBudgetStyle();
    end;

    local procedure SetBatchFilter()
    begin
        Rec.FilterGroup(2);
        if CurrentTemplateName <> '' then
            Rec.SetRange("Journal Template Name", CurrentTemplateName)
        else
            Rec.SetRange("Journal Template Name");
        if CurrentBatchName <> '' then
            Rec.SetRange("Batch Name", CurrentBatchName)
        else
            Rec.SetRange("Batch Name");
        Rec.FilterGroup(0);
    end;

    /// <summary>
    /// Sets the template name filter from external caller.
    /// </summary>
    procedure SetTemplateName(TemplateName: Code[10])
    begin
        CurrentTemplateName := TemplateName;
    end;

    /// <summary>
    /// Sets the batch name filter from external caller.
    /// </summary>
    procedure SetBatchName(BatchName: Code[10])
    begin
        CurrentBatchName := BatchName;
    end;

    local procedure SetDimensionVisibility()
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        GeneralLedgerSetup.Get();
        GlobalDim1Visible := GeneralLedgerSetup."Global Dimension 1 Code" <> '';
        GlobalDim2Visible := GeneralLedgerSetup."Global Dimension 2 Code" <> '';
    end;

    local procedure SetStatusStyle()
    begin
        case Rec.Status of
            Rec.Status::Open:
                StatusStyle := 'Standard';
            Rec.Status::"Pending Approval":
                StatusStyle := 'Attention';
            Rec.Status::Approved:
                StatusStyle := 'Favorable';
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';
            Rec.Status::Posted:
                StatusStyle := 'Subordinate';
        end;
    end;

    local procedure SetAmountStyle()
    begin
        if Rec.Amount >= 0 then
            AmountStyle := 'Favorable'
        else
            AmountStyle := 'Unfavorable';
    end;

    local procedure SetNewBudgetStyle()
    begin
        if Rec."New Budget" >= 0 then
            NewBudgetStyle := 'Favorable'
        else
            NewBudgetStyle := 'Unfavorable';
    end;
}
