codeunit 55581 NGT_ValidationMessage
{
    //#region KR041
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post (Yes/No)", 'OnBeforeConfirmSalesPost', '', false, false)]
    local procedure OnBeforePostSalesDocSalesPostYN_PostingDateConfirmMessage(var SalesHeader: Record "Sales Header"; var HideDialog: Boolean; var IsHandled: Boolean; var DefaultOption: Integer; var PostAndSend: Boolean)
    begin
        if SalesHeader."Document Type" = SalesHeader."Document Type"::Order then begin
            SalesHeader.TestField("Requested Delivery Date");
            SalesHeader.TestField("Promised Delivery Date");
        end;
        if Confirm(StrSubstNo(PostingDateConfirmQst, SalesHeader."Posting Date"), true) then IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterCheckSalesApprovalPossible', '', false, false)]
    local procedure OnAfterCheckSalesApprovalPossibleApprovalsMgmt_PostingDateConfirmMessage(var SalesHeader: Record "Sales Header")
    begin
        if Confirm(StrSubstNo(PostingDateConfirmQst, SalesHeader."Posting Date"), true) then Error('');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnValidatePostingDateOnBeforeAssignDocumentDate', '', false, false)]
    local procedure OnValidatePostingDateOnBeforeAssignDocumentDate_SalesHeader(var SalesHeader: Record "Sales Header"; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post (Yes/No)", 'OnBeforeConfirmPost', '', false, false)]
    local procedure OnBeforeConfirmPostPurchPostYN_PostingDateConfirmMessage(var PurchaseHeader: Record "Purchase Header"; var HideDialog: Boolean; var IsHandled: Boolean; var DefaultOption: Integer)
    begin
        if Confirm(StrSubstNo(PostingDateConfirmQst, PurchaseHeader."Posting Date"), true) then IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterCheckPurchaseApprovalPossible', '', false, false)]
    local procedure OnAfterCheckPurchaseApprovalPossibleApprovalsMgmt_PostingDateConfirmMessage(var PurchaseHeader: Record "Purchase Header")
    begin
        if Confirm(StrSubstNo(PostingDateConfirmQst, PurchaseHeader."Posting Date"), true) then Error('');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnBeforeValidateDocumentDateWithPostingDate', '', false, false)]
    local procedure OnBeforeValidateDocumentDateWithPostingDate_PurchaseHeader(var PurchaseHeader: Record "Purchase Header"; CallingFieldNo: Integer; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;
    //#endregion KR041
    var
        PostingDateConfirmQst: Label 'Posting Date is %1\Do you want to update?', Comment = '%1 = Posting Date';
        NoRecordsAndErrorsMsg: Label '%1 errors found.\%2 records inserted.\%3 records modified.', Comment = '%1 = number of errors, %2 = number of records inserted, %3 = number of records modified';
}