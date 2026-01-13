/// <summary>
/// Workflow event handlers for budget transfer and revision journals.
/// Registers events and responses with BC's workflow management.
/// </summary>
codeunit 64616 NGT_BudgetJnlWFEventHandler
{
    Access = Internal;

    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
        WorkflowResponseHandling: Codeunit "Workflow Response Handling";

        // Event descriptions
        TransferJnlSendForApprovalEventDescTxt: Label 'Approval of a budget transfer journal line is requested.';
        TransferJnlApprovalRequestCancelledEventDescTxt: Label 'An approval request for a budget transfer journal line is cancelled.';
        RevisionJnlSendForApprovalEventDescTxt: Label 'Approval of a budget revision journal line is requested.';
        RevisionJnlApprovalRequestCancelledEventDescTxt: Label 'An approval request for a budget revision journal line is cancelled.';

    #region Workflow Event Registration

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', false, false)]
    local procedure OnAddWorkflowEventsToLibrary()
    begin
        // Register transfer journal events
        WorkflowEventHandling.AddEventToLibrary(
            GetTransferJnlSendForApprovalEventCode(),
            Database::NGT_BudgetTransferJnlLine,
            TransferJnlSendForApprovalEventDescTxt,
            0,
            false);

        WorkflowEventHandling.AddEventToLibrary(
            GetTransferJnlApprovalRequestCancelledEventCode(),
            Database::NGT_BudgetTransferJnlLine,
            TransferJnlApprovalRequestCancelledEventDescTxt,
            0,
            false);

        // Register revision journal events
        WorkflowEventHandling.AddEventToLibrary(
            GetRevisionJnlSendForApprovalEventCode(),
            Database::NGT_BudgetRevisionJnlLine,
            RevisionJnlSendForApprovalEventDescTxt,
            0,
            false);

        WorkflowEventHandling.AddEventToLibrary(
            GetRevisionJnlApprovalRequestCancelledEventCode(),
            Database::NGT_BudgetRevisionJnlLine,
            RevisionJnlApprovalRequestCancelledEventDescTxt,
            0,
            false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventPredecessorsToLibrary', '', false, false)]
    local procedure OnAddWorkflowEventPredecessorsToLibrary(EventFunctionName: Code[128])
    begin
        case EventFunctionName of
            GetTransferJnlApprovalRequestCancelledEventCode():
                WorkflowEventHandling.AddEventPredecessor(
                    GetTransferJnlApprovalRequestCancelledEventCode(),
                    GetTransferJnlSendForApprovalEventCode());
            GetRevisionJnlApprovalRequestCancelledEventCode():
                WorkflowEventHandling.AddEventPredecessor(
                    GetRevisionJnlApprovalRequestCancelledEventCode(),
                    GetRevisionJnlSendForApprovalEventCode());
        end;
    end;

    #endregion

    #region Workflow Response Registration

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnAddWorkflowResponsesToLibrary', '', false, false)]
    local procedure OnAddWorkflowResponsesToLibrary()
    begin
        WorkflowResponseHandling.AddResponseToLibrary(
            GetSetTransferJnlStatusToPendingApprovalCode(),
            Database::NGT_BudgetTransferJnlLine,
            'Set budget transfer journal line status to Pending Approval.',
            'GROUP 0');

        WorkflowResponseHandling.AddResponseToLibrary(
            GetOpenTransferJnlLineCode(),
            Database::NGT_BudgetTransferJnlLine,
            'Reopen the budget transfer journal line.',
            'GROUP 0');

        WorkflowResponseHandling.AddResponseToLibrary(
            GetSetRevisionJnlStatusToPendingApprovalCode(),
            Database::NGT_BudgetRevisionJnlLine,
            'Set budget revision journal line status to Pending Approval.',
            'GROUP 0');

        WorkflowResponseHandling.AddResponseToLibrary(
            GetOpenRevisionJnlLineCode(),
            Database::NGT_BudgetRevisionJnlLine,
            'Reopen the budget revision journal line.',
            'GROUP 0');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnExecuteWorkflowResponse', '', false, false)]
    local procedure OnExecuteWorkflowResponse(var ResponseExecuted: Boolean; Variant: Variant; xVariant: Variant; ResponseWorkflowStepInstance: Record "Workflow Step Instance")
    var
        TransferJnlLine: Record NGT_BudgetTransferJnlLine;
        RevisionJnlLine: Record NGT_BudgetRevisionJnlLine;
    begin
        case ResponseWorkflowStepInstance."Function Name" of
            GetSetTransferJnlStatusToPendingApprovalCode():
                begin
                    TransferJnlLine := Variant;
                    SetTransferJnlLinePendingApproval(TransferJnlLine);
                    ResponseExecuted := true;
                end;
            GetOpenTransferJnlLineCode():
                begin
                    TransferJnlLine := Variant;
                    ReopenTransferJnlLine(TransferJnlLine);
                    ResponseExecuted := true;
                end;
            GetSetRevisionJnlStatusToPendingApprovalCode():
                begin
                    RevisionJnlLine := Variant;
                    SetRevisionJnlLinePendingApproval(RevisionJnlLine);
                    ResponseExecuted := true;
                end;
            GetOpenRevisionJnlLineCode():
                begin
                    RevisionJnlLine := Variant;
                    ReopenRevisionJnlLine(RevisionJnlLine);
                    ResponseExecuted := true;
                end;
        end;
    end;

    #endregion

    #region Event Subscribers for Budget Journal Approval

    [EventSubscriber(ObjectType::Codeunit, Codeunit::NGT_BudgetJnlApprovalMgmt, 'OnSendTransferJnlLineForApproval', '', false, false)]
    local procedure RunWorkflowOnSendTransferJnlLineForApproval(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(GetTransferJnlSendForApprovalEventCode(), TransferJnlLine);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::NGT_BudgetJnlApprovalMgmt, 'OnCancelTransferJnlApprovalRequest', '', false, false)]
    local procedure RunWorkflowOnCancelTransferJnlApprovalRequest(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(GetTransferJnlApprovalRequestCancelledEventCode(), TransferJnlLine);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::NGT_BudgetJnlApprovalMgmt, 'OnSendRevisionJnlLineForApproval', '', false, false)]
    local procedure RunWorkflowOnSendRevisionJnlLineForApproval(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(GetRevisionJnlSendForApprovalEventCode(), RevisionJnlLine);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::NGT_BudgetJnlApprovalMgmt, 'OnCancelRevisionJnlApprovalRequest', '', false, false)]
    local procedure RunWorkflowOnCancelRevisionJnlApprovalRequest(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(GetRevisionJnlApprovalRequestCancelledEventCode(), RevisionJnlLine);
    end;

    #endregion

    #region Response Implementations

    local procedure SetTransferJnlLinePendingApproval(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
        TransferJnlLine.Status := TransferJnlLine.Status::"Pending Approval";
        TransferJnlLine.Modify(true);
    end;

    local procedure ReopenTransferJnlLine(var TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    begin
        TransferJnlLine.Status := TransferJnlLine.Status::Open;
        TransferJnlLine."Approved By" := '';
        TransferJnlLine."Approved DateTime" := 0DT;
        TransferJnlLine.Modify(true);
    end;

    local procedure SetRevisionJnlLinePendingApproval(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
        RevisionJnlLine.Status := RevisionJnlLine.Status::"Pending Approval";
        RevisionJnlLine.Modify(true);
    end;

    local procedure ReopenRevisionJnlLine(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
        RevisionJnlLine.Status := RevisionJnlLine.Status::Open;
        RevisionJnlLine."Approved By" := '';
        RevisionJnlLine."Approved DateTime" := 0DT;
        RevisionJnlLine.Modify(true);
    end;

    #endregion

    #region Event Code Getters

    procedure GetTransferJnlSendForApprovalEventCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('RunWorkflowOnSendBudgetTransferJnlForApprovalCode'), 1, 128));
    end;

    procedure GetTransferJnlApprovalRequestCancelledEventCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('RunWorkflowOnCancelBudgetTransferJnlApprovalReqCode'), 1, 128));
    end;

    procedure GetRevisionJnlSendForApprovalEventCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('RunWorkflowOnSendBudgetRevisionJnlForApprovalCode'), 1, 128));
    end;

    procedure GetRevisionJnlApprovalRequestCancelledEventCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('RunWorkflowOnCancelBudgetRevisionJnlApprovalReqCode'), 1, 128));
    end;

    #endregion

    #region Response Code Getters

    procedure GetSetTransferJnlStatusToPendingApprovalCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('SetBudgetTransferJnlStatusToPendingApprovalCode'), 1, 128));
    end;

    procedure GetOpenTransferJnlLineCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('ReopenBudgetTransferJnlLineCode'), 1, 128));
    end;

    procedure GetSetRevisionJnlStatusToPendingApprovalCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('SetBudgetRevisionJnlStatusToPendingApprovalCode'), 1, 128));
    end;

    procedure GetOpenRevisionJnlLineCode(): Code[128]
    begin
        exit(CopyStr(UpperCase('ReopenBudgetRevisionJnlLineCode'), 1, 128));
    end;

    #endregion
}
