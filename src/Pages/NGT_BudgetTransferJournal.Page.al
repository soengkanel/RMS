/// <summary>
/// Worksheet page for budget transfer journal entries.
/// Allows users to transfer budget between accounts and dimensions.
/// </summary>
page 64300 NGT_BudgetTransferJournal
{
    Caption = 'Budget Transfer Journal';
    PageType = Worksheet;
    SourceTable = NGT_BudgetTransferJnlLine;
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
                    TableRelation = NGT_BudgetJournalTemplate.Name where(Type = const(Transfer));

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
                    ToolTip = 'Specifies the posting date for the transfer.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document number.';
                }
                field("From G/L Account No."; Rec."From G/L Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the source G/L account to transfer budget from.';
                }
                field("From Global Dim 1 Code"; Rec."From Global Dim 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the source Global Dimension 1 code.';
                    Visible = GlobalDim1Visible;
                }
                field("From Global Dim 2 Code"; Rec."From Global Dim 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the source Global Dimension 2 code.';
                    Visible = GlobalDim2Visible;
                }
                field("To G/L Account No."; Rec."To G/L Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination G/L account to transfer budget to.';
                }
                field("To Global Dim 1 Code"; Rec."To Global Dim 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination Global Dimension 1 code.';
                    Visible = GlobalDim1Visible;
                }
                field("To Global Dim 2 Code"; Rec."To Global Dim 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination Global Dimension 2 code.';
                    Visible = GlobalDim2Visible;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the amount to transfer.';
                }
                field("Reason Code"; Rec."Reason Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the reason code for the transfer.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the transfer.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the journal line.';
                    StyleExpr = StatusStyle;
                }
                field("Source Available"; Rec."Source Available")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the available budget at the source.';
                    Editable = false;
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
                    TransferPostUtil: Codeunit NGT_BudgetTransferPostUtil;
                begin
                    TransferPostUtil.RegisterBatch(CurrentTemplateName, CurrentBatchName);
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
                    BudgetJnlApprovalMgmt.SendTransferJnlLineForApproval(Rec);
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
                    BudgetJnlApprovalMgmt.CancelTransferJnlApprovalRequest(Rec);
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
                    BudgetJnlApprovalMgmt.ApproveTransferJnlLine(Rec);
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
                    BudgetJnlApprovalMgmt.RejectTransferJnlLine(Rec);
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
            action(RefreshAvailable)
            {
                Caption = 'Refresh Available';
                ToolTip = 'Refresh the source available amount.';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                begin
                    RefreshSourceAvailable();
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

    local procedure RefreshSourceAvailable()
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
    begin
        if Rec."From G/L Account No." = '' then
            exit;

        BudgetControlSetup.GetSetup();

        BudgetSnapshotHelper.BuildSnapshot(
            BudgetControlSetup."G/L Budget Name",
            Rec."From G/L Account No.",
            Rec."Posting Date",
            0,
            0,
            BudgetSnapshot);

        Rec."Source Available" := BudgetSnapshot."Available Amount";
        Rec.Modify(false);
    end;
}
