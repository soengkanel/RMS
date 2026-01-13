/// <summary>
/// Event management codeunit for budget control on General Journal postings.
/// Subscribes to Gen. Journal Line validation and posting events.
/// </summary>
codeunit 64611 NGT_BudgetGenJnlEventMgmt
{
    Access = Internal;

    var
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;

        // Error messages
        BudgetExceededBlockErr: Label 'Cannot post. Budget exceeded for G/L Account %1. Available: %2, Requested: %3.', Comment = '%1=Account, %2=Available, %3=Requested';
        BudgetExceededWarningMsg: Label 'Warning: Budget exceeded for G/L Account %1. Available: %2, Requested: %3.', Comment = '%1=Account, %2=Available, %3=Requested';

    #region Gen. Journal Post Events

    // Event: OnBeforeCode - Validate entire batch before posting
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post", 'OnBeforeCode', '', false, false)]
    local procedure OnBeforeGenJnlPostCode(var GenJournalLine: Record "Gen. Journal Line"; var HideDialog: Boolean)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();

        // Check if G/L Journal budget control is enabled
        if not BudgetControlSetup.IsGLJournalControlEnabled() then
            exit;

        // Validate all lines in the batch
        if not ValidateGenJnlBatch(GenJournalLine, BudgetControlSetup) then begin
            if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then
                Error(GetBatchValidationError(GenJournalLine));
        end;
    end;

    // Event: OnBeforePostGenJnlLine - Validate individual line before posting
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforePostGenJnlLine', '', false, false)]
    local procedure OnBeforePostGenJnlLine(var GenJournalLine: Record "Gen. Journal Line"; Balancing: Boolean)
    var
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        ValidationResult: Enum NGT_BudgetValidationResult;
    begin
        BudgetControlSetup.GetSetup();

        // Check if G/L Journal budget control is enabled
        if not BudgetControlSetup.IsGLJournalControlEnabled() then
            exit;

        // Only validate G/L Account lines with debit amounts
        if not ShouldValidateLine(GenJournalLine) then
            exit;

        // Perform validation
        ValidationResult := BudgetControlUtility.ValidateGenJnlLine(GenJournalLine, BudgetSnapshot);

        // Handle result
        case ValidationResult of
            ValidationResult::Failed:
                if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then
                    Error(BudgetExceededBlockErr,
                        GenJournalLine."Account No.",
                        BudgetSnapshot."Available Amount",
                        BudgetSnapshot."Requested Amount");
            ValidationResult::Warning:
                // Log warning but allow posting
                LogBudgetWarning(GenJournalLine, BudgetSnapshot);
        end;
    end;

    // Event: OnAfterPostGenJnlLine - Create consumption entry after posting
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnAfterPostGenJnlLine', '', false, false)]
    local procedure OnAfterPostGenJnlLine(var GenJournalLine: Record "Gen. Journal Line"; Balancing: Boolean)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();

        // Check if G/L Journal budget control is enabled
        if not BudgetControlSetup.IsGLJournalControlEnabled() then
            exit;

        // Only process G/L Account lines with debit amounts
        if not ShouldValidateLine(GenJournalLine) then
            exit;

        // Create consumption entry
        CreateConsumptionEntry(GenJournalLine);
    end;

    #endregion

    #region Batch Validation

    local procedure ValidateGenJnlBatch(var GenJournalLine: Record "Gen. Journal Line"; BudgetControlSetup: Record NGT_BudgetControlSetup): Boolean
    var
        GenJnlLine: Record "Gen. Journal Line";
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        ValidationResult: Enum NGT_BudgetValidationResult;
        HasFailures: Boolean;
    begin
        HasFailures := false;

        // Copy filters from the current line
        GenJnlLine.CopyFilters(GenJournalLine);

        // If no filter, filter by template and batch
        if GenJnlLine.GetFilters = '' then begin
            GenJnlLine.SetRange("Journal Template Name", GenJournalLine."Journal Template Name");
            GenJnlLine.SetRange("Journal Batch Name", GenJournalLine."Journal Batch Name");
        end;

        if GenJnlLine.FindSet() then
            repeat
                if ShouldValidateLine(GenJnlLine) then begin
                    ValidationResult := BudgetControlUtility.ValidateGenJnlLine(GenJnlLine, BudgetSnapshot);

                    if ValidationResult = ValidationResult::Failed then
                        HasFailures := true;
                end;
            until GenJnlLine.Next() = 0;

        exit(not HasFailures);
    end;

    local procedure GetBatchValidationError(GenJournalLine: Record "Gen. Journal Line"): Text
    var
        GenJnlLine: Record "Gen. Journal Line";
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        ValidationResult: Enum NGT_BudgetValidationResult;
        ErrorText: Text;
    begin
        GenJnlLine.SetRange("Journal Template Name", GenJournalLine."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", GenJournalLine."Journal Batch Name");

        if GenJnlLine.FindSet() then
            repeat
                if ShouldValidateLine(GenJnlLine) then begin
                    ValidationResult := BudgetControlUtility.ValidateGenJnlLine(GenJnlLine, BudgetSnapshot);

                    if ValidationResult = ValidationResult::Failed then begin
                        if ErrorText <> '' then
                            ErrorText += '\';
                        ErrorText += StrSubstNo('Line %1: %2',
                            GenJnlLine."Line No.",
                            BudgetSnapshot."Validation Message");
                    end;
                end;
            until GenJnlLine.Next() = 0;

        if ErrorText = '' then
            ErrorText := 'Budget validation failed.';

        exit(ErrorText);
    end;

    #endregion

    #region Validation Helpers

    local procedure ShouldValidateLine(GenJournalLine: Record "Gen. Journal Line"): Boolean
    begin
        // Only validate G/L Account entries
        if GenJournalLine."Account Type" <> GenJournalLine."Account Type"::"G/L Account" then
            exit(false);

        // Only validate debit entries (expenses)
        if GenJournalLine."Debit Amount" <= 0 then
            if GenJournalLine.Amount <= 0 then
                exit(false);

        // Skip system entries
        if GenJournalLine."System-Created Entry" then
            exit(false);

        exit(true);
    end;

    local procedure LogBudgetWarning(GenJournalLine: Record "Gen. Journal Line"; BudgetSnapshot: Record NGT_BudgetSnapshot)
    begin
        // Log warning to activity log or message
        // For now, just display message (in background jobs this would log)
        Message(BudgetExceededWarningMsg,
            GenJournalLine."Account No.",
            BudgetSnapshot."Available Amount",
            BudgetSnapshot."Requested Amount");
    end;

    #endregion

    #region Consumption Entry Creation

    local procedure CreateConsumptionEntry(GenJournalLine: Record "Gen. Journal Line")
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        BudgetAccountMapper: Codeunit NGT_BudgetAccountMapper;
        Amount: Decimal;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        // Check if account is excluded
        if BudgetAccountMapper.IsAccountExcludedFromBudget(GenJournalLine."Account No.") then
            exit;

        // Get amount (debit = expense)
        Amount := GetGenJnlLineAmount(GenJournalLine);
        if Amount <= 0 then
            exit;

        SourceType := SourceType::"General Journal";

        BudgetCommitmentEntry.CreateEntry(
            "NGT_BudgetEntryType"::Consumption,
            GenJournalLine."Account No.",
            GenJournalLine."Posting Date",
            Amount,
            GenJournalLine."Dimension Set ID",
            SourceType,
            GenJournalLine."Document No.",
            GenJournalLine."Line No.",
            CopyStr(GenJournalLine.Description, 1, 100));
    end;

    local procedure GetGenJnlLineAmount(GenJournalLine: Record "Gen. Journal Line"): Decimal
    begin
        if GenJournalLine."Debit Amount" <> 0 then
            exit(GenJournalLine."Debit Amount");

        if GenJournalLine.Amount > 0 then
            exit(GenJournalLine.Amount);

        exit(0);
    end;

    #endregion
}
