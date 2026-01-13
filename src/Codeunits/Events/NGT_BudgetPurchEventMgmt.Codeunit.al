/// <summary>
/// Event management codeunit for budget control on Purchase documents.
/// Subscribes to Purchase Line validations, Release, Approval, and Posting events.
/// </summary>
codeunit 64610 NGT_BudgetPurchEventMgmt
{
    Access = Internal;
    SingleInstance = true;

    var
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetAccountMapper: Codeunit NGT_BudgetAccountMapper;

        // Error messages
        BudgetExceededBlockErr: Label 'Cannot proceed. Budget exceeded on one or more lines. Please review lines with Failed budget status.';
        BudgetCheckFailedLineErr: Label 'Line %1: Budget check failed for G/L Account %2. %3', Comment = '%1=Line No., %2=Account, %3=Message';

    #region Purchase Line Field Validation Events

    // Event: OnAfterValidateEvent for Purchase Line - No. field
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'No.', false, false)]
    local procedure OnAfterValidatePurchLineNo(var Rec: Record "Purchase Line"; var xRec: Record "Purchase Line"; CurrFieldNo: Integer)
    begin
        if not ShouldValidateLine(Rec) then
            exit;

        PerformLightValidation(Rec);
    end;

    // Event: OnAfterValidateEvent for Purchase Line - Quantity field
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Quantity', false, false)]
    local procedure OnAfterValidatePurchLineQuantity(var Rec: Record "Purchase Line"; var xRec: Record "Purchase Line"; CurrFieldNo: Integer)
    begin
        if not ShouldValidateLine(Rec) then
            exit;

        PerformLightValidation(Rec);
    end;

    // Event: OnAfterValidateEvent for Purchase Line - Direct Unit Cost field
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Direct Unit Cost', false, false)]
    local procedure OnAfterValidatePurchLineDirectUnitCost(var Rec: Record "Purchase Line"; var xRec: Record "Purchase Line"; CurrFieldNo: Integer)
    begin
        if not ShouldValidateLine(Rec) then
            exit;

        PerformLightValidation(Rec);
    end;

    // Event: OnAfterValidateEvent for Purchase Line - Line Amount field
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Line Amount', false, false)]
    local procedure OnAfterValidatePurchLineAmount(var Rec: Record "Purchase Line"; var xRec: Record "Purchase Line"; CurrFieldNo: Integer)
    begin
        if not ShouldValidateLine(Rec) then
            exit;

        PerformLightValidation(Rec);
    end;

    // Event: OnAfterValidateEvent for Purchase Line - Dimension Set ID (dimensions changed)
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Dimension Set ID', false, false)]
    local procedure OnAfterValidatePurchLineDimensionSetID(var Rec: Record "Purchase Line"; var xRec: Record "Purchase Line"; CurrFieldNo: Integer)
    begin
        if not ShouldValidateLine(Rec) then
            exit;

        PerformLightValidation(Rec);
    end;

    #endregion

    #region Release Purchase Document Events

    // Event: OnBeforeReleasePurchaseDoc - Hard validate before release
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReleasePurchaseDoc', '', false, false)]
    local procedure OnBeforeReleasePurchaseDoc(var PurchaseHeader: Record "Purchase Header"; PreviewMode: Boolean; var SkipCheckReleaseRestrictions: Boolean; var IsHandled: Boolean)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        if IsHandled then
            exit;

        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        // Only validate Orders and Invoices
        if not (PurchaseHeader."Document Type" in [PurchaseHeader."Document Type"::Order, PurchaseHeader."Document Type"::Invoice]) then
            exit;

        BudgetControlSetup.GetSetup();

        // Perform hard validation on all lines
        if not ValidateAllPurchaseLines(PurchaseHeader, true) then begin
            if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then begin
                IsHandled := true;
                Error(BudgetExceededBlockErr);
            end;
        end;

        // Create encumbrance entries on successful release
        if not PreviewMode then
            CreateEncumbranceEntries(PurchaseHeader);
    end;

    // Event: OnAfterReopenPurchaseDoc - Close encumbrance entries
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReopenPurchaseDoc', '', false, false)]
    local procedure OnAfterReopenPurchaseDoc(var PurchaseHeader: Record "Purchase Header")
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        // Reverse encumbrance entries when document is reopened
        ReverseEncumbranceEntries(PurchaseHeader);

        // Reset budget status on lines
        ResetBudgetStatusOnLines(PurchaseHeader);
    end;

    #endregion

    #region Approval Events

    // Event: OnAfterCheckPurchaseApprovalPossible - Validate before sending for approval
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterCheckPurchaseApprovalPossible', '', false, false)]
    local procedure OnAfterCheckPurchaseApprovalPossible(var PurchaseHeader: Record "Purchase Header")
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        BudgetControlSetup.GetSetup();

        // Validate before approval if configured to block
        if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then begin
            if not ValidateAllPurchaseLines(PurchaseHeader, true) then
                Error(BudgetExceededBlockErr);
        end;
    end;

    #endregion

    #region Posting Events

    // Event: OnBeforePostPurchaseDoc - Hard validate before posting
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePostPurchaseDoc', '', false, false)]
    local procedure OnBeforePostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; PreviewMode: Boolean; var HideProgressWindow: Boolean)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        BudgetControlSetup.GetSetup();

        // Hard validate before posting
        if not ValidateAllPurchaseLines(PurchaseHeader, true) then
            if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then
                Error(BudgetExceededBlockErr);
    end;

    // Event: OnAfterPostPurchaseDoc - Update commitment entries after posting
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPostPurchaseDoc', '', false, false)]
    local procedure OnAfterPostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; PurchRcpHdrNo: Code[20]; RetShptHdrNo: Code[20]; PurchInvHdrNo: Code[20]; PurchCrMemoHdrNo: Code[20])
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        // Process based on document type
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order:
                ProcessPostedPurchaseOrder(PurchaseHeader, PurchRcpHdrNo, PurchInvHdrNo);
            PurchaseHeader."Document Type"::Invoice:
                ProcessPostedPurchaseInvoice(PurchaseHeader, PurchInvHdrNo);
        end;
    end;

    #endregion

    #region Light Validation

    local procedure PerformLightValidation(var PurchaseLine: Record "Purchase Line")
    var
        PurchaseHeader: Record "Purchase Header";
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        ValidationResult: Enum NGT_BudgetValidationResult;
        GLAccountNo: Code[20];
    begin
        if not PurchaseHeader.Get(PurchaseLine."Document Type", PurchaseLine."Document No.") then
            exit;

        // Resolve G/L Account
        if not BudgetAccountMapper.ResolveBudgetGLAccount(PurchaseLine, GLAccountNo) then begin
            UpdateLineStatus(PurchaseLine, "NGT_BudgetCheckStatus"::Skipped, '', 0, '');
            exit;
        end;

        // Perform validation
        ValidationResult := BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, PurchaseLine, BudgetSnapshot);

        // Update line status
        UpdateLineStatusFromResult(PurchaseLine, ValidationResult, BudgetSnapshot, GLAccountNo);
    end;

    local procedure ShouldValidateLine(PurchaseLine: Record "Purchase Line"): Boolean
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit(false);

        // Skip non-expense lines
        if PurchaseLine.Type = PurchaseLine.Type::" " then
            exit(false);

        // Skip zero or negative amounts
        if PurchaseLine."Line Amount" <= 0 then
            exit(false);

        exit(true);
    end;

    #endregion

    #region Hard Validation

    local procedure ValidateAllPurchaseLines(PurchaseHeader: Record "Purchase Header"; ShowErrors: Boolean): Boolean
    var
        PurchaseLine: Record "Purchase Line";
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        ValidationResult: Enum NGT_BudgetValidationResult;
        GLAccountNo: Code[20];
        HasFailures: Boolean;
    begin
        HasFailures := false;

        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchaseLine.SetFilter(Type, '<>%1', PurchaseLine.Type::" ");
        PurchaseLine.SetFilter("Line Amount", '>0');

        if PurchaseLine.FindSet() then
            repeat
                // Resolve G/L Account
                if BudgetAccountMapper.ResolveBudgetGLAccount(PurchaseLine, GLAccountNo) then begin
                    // Perform validation
                    ValidationResult := BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, PurchaseLine, BudgetSnapshot);

                    // Update line status
                    UpdateLineStatusFromResult(PurchaseLine, ValidationResult, BudgetSnapshot, GLAccountNo);

                    if ValidationResult = ValidationResult::Failed then
                        HasFailures := true;
                end else begin
                    UpdateLineStatus(PurchaseLine, "NGT_BudgetCheckStatus"::Skipped, '', 0, '');
                end;
            until PurchaseLine.Next() = 0;

        exit(not HasFailures);
    end;

    #endregion

    #region Encumbrance Management

    local procedure CreateEncumbranceEntries(PurchaseHeader: Record "Purchase Header")
    var
        PurchaseLine: Record "Purchase Line";
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        GLAccountNo: Code[20];
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        // Determine source type
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order:
                SourceType := SourceType::"Purchase Order";
            PurchaseHeader."Document Type"::Invoice:
                SourceType := SourceType::"Purchase Invoice";
            else
                exit;
        end;

        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchaseLine.SetFilter(Type, '<>%1', PurchaseLine.Type::" ");
        PurchaseLine.SetFilter("Line Amount", '>0');

        if PurchaseLine.FindSet() then
            repeat
                if BudgetAccountMapper.ResolveBudgetGLAccount(PurchaseLine, GLAccountNo) then begin
                    BudgetCommitmentEntry.CreateEntry(
                        "NGT_BudgetEntryType"::Encumbrance,
                        GLAccountNo,
                        PurchaseHeader."Posting Date",
                        PurchaseLine."Line Amount",
                        PurchaseLine."Dimension Set ID",
                        SourceType,
                        PurchaseHeader."No.",
                        PurchaseLine."Line No.",
                        CopyStr(PurchaseLine.Description, 1, 100));
                end;
            until PurchaseLine.Next() = 0;
    end;

    local procedure ReverseEncumbranceEntries(PurchaseHeader: Record "Purchase Header")
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        // Determine source type
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order:
                SourceType := SourceType::"Purchase Order";
            PurchaseHeader."Document Type"::Invoice:
                SourceType := SourceType::"Purchase Invoice";
            else
                exit;
        end;

        BudgetCommitmentEntry.SetRange("Source Type", SourceType);
        BudgetCommitmentEntry.SetRange("Source No.", PurchaseHeader."No.");
        BudgetCommitmentEntry.SetRange("Entry Type", "NGT_BudgetEntryType"::Encumbrance);
        BudgetCommitmentEntry.SetRange(Reversed, false);

        if BudgetCommitmentEntry.FindSet() then
            repeat
                BudgetCommitmentEntry.ReverseEntry();
            until BudgetCommitmentEntry.Next() = 0;
    end;

    local procedure ProcessPostedPurchaseOrder(PurchaseHeader: Record "Purchase Header"; PurchRcpHdrNo: Code[20]; PurchInvHdrNo: Code[20])
    begin
        // When invoice is posted from order:
        // 1. Reverse encumbrance for invoiced quantity
        // 2. Create consumption entry for invoiced amount

        if PurchInvHdrNo <> '' then begin
            ReverseEncumbranceForInvoicedLines(PurchaseHeader, PurchInvHdrNo);
            CreateConsumptionFromInvoice(PurchInvHdrNo);
        end;
    end;

    local procedure ProcessPostedPurchaseInvoice(PurchaseHeader: Record "Purchase Header"; PurchInvHdrNo: Code[20])
    begin
        // For direct invoices:
        // 1. Reverse any encumbrance entries
        // 2. Create consumption entry

        ReverseEncumbranceEntries(PurchaseHeader);

        if PurchInvHdrNo <> '' then
            CreateConsumptionFromInvoice(PurchInvHdrNo);
    end;

    local procedure ReverseEncumbranceForInvoicedLines(PurchaseHeader: Record "Purchase Header"; PurchInvHdrNo: Code[20])
    var
        PurchInvLine: Record "Purch. Inv. Line";
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        SourceType := SourceType::"Purchase Order";

        PurchInvLine.SetRange("Document No.", PurchInvHdrNo);
        PurchInvLine.SetFilter(Type, '<>%1', PurchInvLine.Type::" ");

        if PurchInvLine.FindSet() then
            repeat
                // Find and reverse matching encumbrance
                BudgetCommitmentEntry.SetRange("Source Type", SourceType);
                BudgetCommitmentEntry.SetRange("Source No.", PurchInvLine."Order No.");
                BudgetCommitmentEntry.SetRange("Source Line No.", PurchInvLine."Order Line No.");
                BudgetCommitmentEntry.SetRange("Entry Type", "NGT_BudgetEntryType"::Encumbrance);
                BudgetCommitmentEntry.SetRange(Reversed, false);

                if BudgetCommitmentEntry.FindSet() then
                    repeat
                        BudgetCommitmentEntry.ReverseEntry();
                    until BudgetCommitmentEntry.Next() = 0;
            until PurchInvLine.Next() = 0;
    end;

    local procedure CreateConsumptionFromInvoice(PurchInvHdrNo: Code[20])
    var
        PurchInvHeader: Record "Purch. Inv. Header";
        PurchInvLine: Record "Purch. Inv. Line";
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        GLAccountNo: Code[20];
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        if not PurchInvHeader.Get(PurchInvHdrNo) then
            exit;

        SourceType := SourceType::"Purchase Invoice";

        PurchInvLine.SetRange("Document No.", PurchInvHdrNo);
        PurchInvLine.SetFilter(Type, '<>%1', PurchInvLine.Type::" ");
        PurchInvLine.SetFilter("Line Amount", '>0');

        if PurchInvLine.FindSet() then
            repeat
                if ResolveInvoiceLineGLAccount(PurchInvLine, GLAccountNo) then begin
                    BudgetCommitmentEntry.CreateEntry(
                        "NGT_BudgetEntryType"::Consumption,
                        GLAccountNo,
                        PurchInvHeader."Posting Date",
                        PurchInvLine."Line Amount",
                        PurchInvLine."Dimension Set ID",
                        SourceType,
                        PurchInvHdrNo,
                        PurchInvLine."Line No.",
                        CopyStr(PurchInvLine.Description, 1, 100));
                end;
            until PurchInvLine.Next() = 0;
    end;

    local procedure ResolveInvoiceLineGLAccount(PurchInvLine: Record "Purch. Inv. Line"; var GLAccountNo: Code[20]): Boolean
    var
        PurchaseLine: Record "Purchase Line";
    begin
        // Convert invoice line to purchase line format for account resolution
        PurchaseLine.Init();
        PurchaseLine.Type := PurchInvLine.Type;
        PurchaseLine."No." := PurchInvLine."No.";
        PurchaseLine."Gen. Bus. Posting Group" := PurchInvLine."Gen. Bus. Posting Group";
        PurchaseLine."Gen. Prod. Posting Group" := PurchInvLine."Gen. Prod. Posting Group";
        PurchaseLine."Location Code" := PurchInvLine."Location Code";

        exit(BudgetAccountMapper.ResolveBudgetGLAccount(PurchaseLine, GLAccountNo));
    end;

    #endregion

    #region Status Update Helpers

    local procedure UpdateLineStatus(var PurchaseLine: Record "Purchase Line"; Status: Enum NGT_BudgetCheckStatus; Message: Text[250]; Available: Decimal; GLAccountNo: Code[20])
    begin
        PurchaseLine."NGT Budget Check Status" := Status;
        PurchaseLine."NGT Budget Message" := Message;
        PurchaseLine."NGT Budget Available" := Available;
        PurchaseLine."NGT Budget G/L Account" := GLAccountNo;
        PurchaseLine.Modify(false);
    end;

    local procedure UpdateLineStatusFromResult(var PurchaseLine: Record "Purchase Line"; ValidationResult: Enum NGT_BudgetValidationResult; BudgetSnapshot: Record NGT_BudgetSnapshot; GLAccountNo: Code[20])
    var
        Status: Enum NGT_BudgetCheckStatus;
    begin
        case ValidationResult of
            ValidationResult::Passed:
                Status := "NGT_BudgetCheckStatus"::Passed;
            ValidationResult::Failed:
                Status := "NGT_BudgetCheckStatus"::Failed;
            ValidationResult::Warning:
                Status := "NGT_BudgetCheckStatus"::Warning;
            ValidationResult::Skipped:
                Status := "NGT_BudgetCheckStatus"::Skipped;
        end;

        UpdateLineStatus(
            PurchaseLine,
            Status,
            CopyStr(BudgetSnapshot."Validation Message", 1, 250),
            BudgetSnapshot."Available Amount",
            GLAccountNo);
    end;

    local procedure ResetBudgetStatusOnLines(PurchaseHeader: Record "Purchase Header")
    var
        PurchaseLine: Record "Purchase Line";
    begin
        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");

        if PurchaseLine.FindSet() then
            repeat
                PurchaseLine."NGT Budget Check Status" := "NGT_BudgetCheckStatus"::Pending;
                PurchaseLine."NGT Budget Message" := '';
                PurchaseLine.Modify(false);
            until PurchaseLine.Next() = 0;
    end;

    #endregion
}
