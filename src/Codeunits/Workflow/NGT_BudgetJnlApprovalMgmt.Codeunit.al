/// <summary>
/// Approval management for budget transfer and revision journals.
/// Integrates with BC's standard Approval Workflow functionality.
/// </summary>
codeunit 64615 NGT_BudgetJnlApprovalMgmt
{
    Access = Public;

    var
        WorkflowManagement: Codeunit "Workflow Management";

        // Error messages
        NoWorkflowEnabledErr: Label 'No approval workflow is enabled for Budget %1 Journal batches.', Comment = '%1=Journal Type';
        ApprovalReqSentMsg: Label 'An approval request has been sent.';
        ApprovalReqCancelledMsg: Label 'The approval request has been cancelled.';
        NoPendingApprovalsErr: Label 'There are no pending approvals for this journal line.';

    #region Transfer Journal Approval

    /// <summary>
    /// Checks if an approval workflow is enabled for transfer journals.
    /// </summary>
    /// <returns>True if workflow enabled; otherwise, false.</returns>
    procedure IsTransferJnlApprovalEnabled(): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(CreateTransferJnlRecord(),
            GetWorkflowEventCode(TransferJnlSendForApprovalEventDescTxt)));
    end;

    /// <summary>
    /// Sends a transfer journal line for approval.
    /// </summary>
    /// <param name="TransferJnlLine">The transfer journal line to approve.</param>
    procedure SendTransferJnlLineForApproval(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        BatchRule: Record NGT_BudgetJournalBatchRule;
    begin
        TransferJnlLine.TestField(Status, TransferJnlLine.Status::Open);
        TransferJnlLine.ValidateForPosting();

        // Check if simple approval is enabled on batch
        if BatchRule.Get(BatchRule."Journal Type"::Transfer, TransferJnlLine."Batch Name") then begin
            if BatchRule."Require Approval" then begin
                if IsTransferJnlApprovalEnabled() then begin
                    // Use workflow approval
                    OnSendTransferJnlLineForApproval(TransferJnlLine);
                end else begin
                    // Use simple approval (single approver from batch rule)
                    TransferJnlLine.Status := TransferJnlLine.Status::"Pending Approval";
                    TransferJnlLine.Modify(true);
                end;
                Message(ApprovalReqSentMsg);
                exit;
            end;
        end;

        // No approval required - auto approve
        TransferJnlLine.Status := TransferJnlLine.Status::Approved;
        TransferJnlLine."Approved By" := CopyStr(UserId(), 1, MaxStrLen(TransferJnlLine."Approved By"));
        TransferJnlLine."Approved DateTime" := CurrentDateTime();
        TransferJnlLine.Modify(true);
    end;

    /// <summary>
    /// Cancels a pending approval request for transfer journal.
    /// </summary>
    /// <param name="TransferJnlLine">The transfer journal line.</param>
    procedure CancelTransferJnlApprovalRequest(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if not (TransferJnlLine.Status = TransferJnlLine.Status::"Pending Approval") then
            exit;

        // Cancel any open approval entries
        ApprovalEntry.SetRange("Table ID", Database::NGT_BudgetTransferJnlLine);
        ApprovalEntry.SetRange("Record ID to Approve", TransferJnlLine.RecordId());
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        if ApprovalEntry.FindSet() then
            repeat
                ApprovalEntry.Status := ApprovalEntry.Status::Canceled;
                ApprovalEntry.Modify(true);
            until ApprovalEntry.Next() = 0;

        OnCancelTransferJnlApprovalRequest(TransferJnlLine);

        TransferJnlLine.Status := TransferJnlLine.Status::Open;
        TransferJnlLine.Modify(true);

        Message(ApprovalReqCancelledMsg);
    end;

    /// <summary>
    /// Approves a transfer journal line (for simple approval mode).
    /// </summary>
    /// <param name="TransferJnlLine">The transfer journal line to approve.</param>
    procedure ApproveTransferJnlLine(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        BatchRule: Record NGT_BudgetJournalBatchRule;
    begin
        TransferJnlLine.TestField(Status, TransferJnlLine.Status::"Pending Approval");

        // Check if current user is the designated approver
        if BatchRule.Get(BatchRule."Journal Type"::Transfer, TransferJnlLine."Batch Name") then
            if BatchRule."Approver User ID" <> '' then
                if UpperCase(UserId()) <> UpperCase(BatchRule."Approver User ID") then
                    Error('You are not the designated approver for this batch.');

        TransferJnlLine.Status := TransferJnlLine.Status::Approved;
        TransferJnlLine."Approved By" := CopyStr(UserId(), 1, MaxStrLen(TransferJnlLine."Approved By"));
        TransferJnlLine."Approved DateTime" := CurrentDateTime();
        TransferJnlLine.Modify(true);

        OnAfterTransferJnlApproved(TransferJnlLine);
    end;

    /// <summary>
    /// Rejects a transfer journal line.
    /// </summary>
    /// <param name="TransferJnlLine">The transfer journal line to reject.</param>
    procedure RejectTransferJnlLine(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
        TransferJnlLine.TestField(Status, TransferJnlLine.Status::"Pending Approval");

        TransferJnlLine.Status := TransferJnlLine.Status::Rejected;
        TransferJnlLine.Modify(true);

        OnAfterTransferJnlRejected(TransferJnlLine);
    end;

    #endregion

    #region Revision Journal Approval

    /// <summary>
    /// Checks if an approval workflow is enabled for revision journals.
    /// </summary>
    /// <returns>True if workflow enabled; otherwise, false.</returns>
    procedure IsRevisionJnlApprovalEnabled(): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(CreateRevisionJnlRecord(),
            GetWorkflowEventCode(RevisionJnlSendForApprovalEventDescTxt)));
    end;

    /// <summary>
    /// Sends a revision journal line for approval.
    /// </summary>
    /// <param name="RevisionJnlLine">The revision journal line to approve.</param>
    procedure SendRevisionJnlLineForApproval(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        BatchRule: Record NGT_BudgetJournalBatchRule;
    begin
        RevisionJnlLine.TestField(Status, RevisionJnlLine.Status::Open);
        RevisionJnlLine.ValidateForPosting();

        // Check if simple approval is enabled on batch
        if BatchRule.Get(BatchRule."Journal Type"::Revision, RevisionJnlLine."Batch Name") then begin
            if BatchRule."Require Approval" then begin
                if IsRevisionJnlApprovalEnabled() then begin
                    // Use workflow approval
                    OnSendRevisionJnlLineForApproval(RevisionJnlLine);
                end else begin
                    // Use simple approval (single approver from batch rule)
                    RevisionJnlLine.Status := RevisionJnlLine.Status::"Pending Approval";
                    RevisionJnlLine.Modify(true);
                end;
                Message(ApprovalReqSentMsg);
                exit;
            end;
        end;

        // No approval required - auto approve
        RevisionJnlLine.Status := RevisionJnlLine.Status::Approved;
        RevisionJnlLine."Approved By" := CopyStr(UserId(), 1, MaxStrLen(RevisionJnlLine."Approved By"));
        RevisionJnlLine."Approved DateTime" := CurrentDateTime();
        RevisionJnlLine.Modify(true);
    end;

    /// <summary>
    /// Cancels a pending approval request for revision journal.
    /// </summary>
    /// <param name="RevisionJnlLine">The revision journal line.</param>
    procedure CancelRevisionJnlApprovalRequest(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if not (RevisionJnlLine.Status = RevisionJnlLine.Status::"Pending Approval") then
            exit;

        // Cancel any open approval entries
        ApprovalEntry.SetRange("Table ID", Database::NGT_BudgetRevisionJnlLine);
        ApprovalEntry.SetRange("Record ID to Approve", RevisionJnlLine.RecordId());
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        if ApprovalEntry.FindSet() then
            repeat
                ApprovalEntry.Status := ApprovalEntry.Status::Canceled;
                ApprovalEntry.Modify(true);
            until ApprovalEntry.Next() = 0;

        OnCancelRevisionJnlApprovalRequest(RevisionJnlLine);

        RevisionJnlLine.Status := RevisionJnlLine.Status::Open;
        RevisionJnlLine.Modify(true);

        Message(ApprovalReqCancelledMsg);
    end;

    /// <summary>
    /// Approves a revision journal line (for simple approval mode).
    /// </summary>
    /// <param name="RevisionJnlLine">The revision journal line to approve.</param>
    procedure ApproveRevisionJnlLine(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        BatchRule: Record NGT_BudgetJournalBatchRule;
    begin
        RevisionJnlLine.TestField(Status, RevisionJnlLine.Status::"Pending Approval");

        // Check if current user is the designated approver
        if BatchRule.Get(BatchRule."Journal Type"::Revision, RevisionJnlLine."Batch Name") then
            if BatchRule."Approver User ID" <> '' then
                if UpperCase(UserId()) <> UpperCase(BatchRule."Approver User ID") then
                    Error('You are not the designated approver for this batch.');

        RevisionJnlLine.Status := RevisionJnlLine.Status::Approved;
        RevisionJnlLine."Approved By" := CopyStr(UserId(), 1, MaxStrLen(RevisionJnlLine."Approved By"));
        RevisionJnlLine."Approved DateTime" := CurrentDateTime();
        RevisionJnlLine.Modify(true);

        OnAfterRevisionJnlApproved(RevisionJnlLine);
    end;

    /// <summary>
    /// Rejects a revision journal line.
    /// </summary>
    /// <param name="RevisionJnlLine">The revision journal line to reject.</param>
    procedure RejectRevisionJnlLine(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
        RevisionJnlLine.TestField(Status, RevisionJnlLine.Status::"Pending Approval");

        RevisionJnlLine.Status := RevisionJnlLine.Status::Rejected;
        RevisionJnlLine.Modify(true);

        OnAfterRevisionJnlRejected(RevisionJnlLine);
    end;

    #endregion

    #region Workflow Event Publishers

    [IntegrationEvent(false, false)]
    local procedure OnSendTransferJnlLineForApproval(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCancelTransferJnlApprovalRequest(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterTransferJnlApproved(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterTransferJnlRejected(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSendRevisionJnlLineForApproval(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCancelRevisionJnlApprovalRequest(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterRevisionJnlApproved(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterRevisionJnlRejected(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
    end;

    #endregion

    #region Helpers

    local procedure CreateTransferJnlRecord(): Record NGT_BudgetTransferJnlLine
    var
        TransferJnlLine: Record NGT_BudgetTransferJnlLine;
    begin
        exit(TransferJnlLine);
    end;

    local procedure CreateRevisionJnlRecord(): Record NGT_BudgetRevisionJnlLine
    var
        RevisionJnlLine: Record NGT_BudgetRevisionJnlLine;
    begin
        exit(RevisionJnlLine);
    end;

    local procedure GetWorkflowEventCode(EventDescription: Text): Code[128]
    begin
        exit(CopyStr(EventDescription, 1, 128));
    end;

    #endregion

    var
        TransferJnlSendForApprovalEventDescTxt: Label 'Approval of a budget transfer journal line is requested.';
        RevisionJnlSendForApprovalEventDescTxt: Label 'Approval of a budget revision journal line is requested.';
}
