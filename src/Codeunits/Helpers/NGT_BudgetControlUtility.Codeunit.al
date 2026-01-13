/// <summary>
/// Utility codeunit for validating budget availability on transactions.
/// Provides validation for purchase lines and general journal lines.
/// </summary>
codeunit 64604 NGT_BudgetControlUtility
{
    Access = Public;

    var
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        BudgetAccountMapper: Codeunit NGT_BudgetAccountMapper;
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        SetupLoaded: Boolean;

        // Error messages
        BudgetExceededErr: Label 'Budget exceeded for G/L Account %1. Available: %2, Requested: %3. Period: %4 to %5.', Comment = '%1=Account, %2=Available, %3=Requested, %4=Start, %5=End';
        BudgetExceededWarningMsg: Label 'Warning: Budget will be exceeded for G/L Account %1. Available: %2, Requested: %3.', Comment = '%1=Account, %2=Available, %3=Requested';
        NoBudgetAllocatedMsg: Label 'No budget allocated for G/L Account %1 in period %2 to %3.', Comment = '%1=Account, %2=Start, %3=End';
        BudgetControlDisabledMsg: Label 'Budget control is disabled.';
        AccountExcludedMsg: Label 'G/L Account %1 is excluded from budget control.', Comment = '%1=Account';
        ValidationPassedMsg: Label 'Budget validation passed. Available: %1, Requested: %2.', Comment = '%1=Available, %2=Requested';
        DocumentTypeNotEnabledMsg: Label 'Budget control is not enabled for this document type.';
        ControlNotEffectiveMsg: Label 'Budget control is not effective for this posting date.';

    #region Public Validation Methods

    /// <summary>
    /// Validates a purchase line against the budget.
    /// </summary>
    /// <param name="PurchaseHeader">The purchase header record.</param>
    /// <param name="PurchaseLine">The purchase line to validate.</param>
    /// <param name="BudgetSnapshot">Returns the budget snapshot with validation result.</param>
    /// <returns>The validation result (Passed, Failed, Warning, Skipped).</returns>
    procedure ValidatePurchaseLine(PurchaseHeader: Record "Purchase Header"; PurchaseLine: Record "Purchase Line"; var BudgetSnapshot: Record NGT_BudgetSnapshot): Enum NGT_BudgetValidationResult
    var
        GLAccountNo: Code[20];
        PostingDate: Date;
        Amount: Decimal;
    begin
        LoadSetup();

        // Check if budget control is enabled
        if not BudgetControlSetup."Enable Budget Control" then begin
            SetSkippedResult(BudgetSnapshot, BudgetControlDisabledMsg);
            exit(BudgetSnapshot."Validation Result");
        end;

        // Check if document type is enabled for budget control
        if not BudgetControlSetup.IsDocumentTypeEnabled(PurchaseHeader."Document Type") then begin
            SetSkippedResult(BudgetSnapshot, DocumentTypeNotEnabledMsg);
            exit(BudgetSnapshot."Validation Result");
        end;

        // Determine posting date - use Budget Date override if set on line
        PostingDate := GetEffectiveBudgetDate(PurchaseHeader, PurchaseLine);

        // Check if budget control is effective for this date
        if not BudgetControlSetup.IsPurchaseControlEffective(PostingDate) then begin
            SetSkippedResult(BudgetSnapshot, ControlNotEffectiveMsg);
            exit(BudgetSnapshot."Validation Result");
        end;

        // Skip zero amount lines
        if PurchaseLine."Line Amount" = 0 then begin
            SetSkippedResult(BudgetSnapshot, 'Line amount is zero.');
            exit(BudgetSnapshot."Validation Result");
        end;

        // Resolve budget G/L account
        if not BudgetAccountMapper.ResolveBudgetGLAccount(PurchaseLine, GLAccountNo) then begin
            SetSkippedResult(BudgetSnapshot, StrSubstNo(AccountExcludedMsg, PurchaseLine."No."));
            exit(BudgetSnapshot."Validation Result");
        end;

        // Get amount
        Amount := GetPurchaseLineAmount(PurchaseLine);

        // Build snapshot and validate
        exit(ValidateAmount(GLAccountNo, PostingDate, PurchaseLine."Dimension Set ID", Amount, BudgetSnapshot));
    end;

    /// <summary>
    /// Validates a general journal line against the budget.
    /// </summary>
    /// <param name="GenJournalLine">The general journal line to validate.</param>
    /// <param name="BudgetSnapshot">Returns the budget snapshot with validation result.</param>
    /// <returns>The validation result (Passed, Failed, Warning, Skipped).</returns>
    procedure ValidateGenJnlLine(GenJournalLine: Record "Gen. Journal Line"; var BudgetSnapshot: Record NGT_BudgetSnapshot): Enum NGT_BudgetValidationResult
    var
        GLAccountNo: Code[20];
        Amount: Decimal;
    begin
        LoadSetup();

        // Check if budget control is enabled
        if not BudgetControlSetup."Enable Budget Control" then begin
            SetSkippedResult(BudgetSnapshot, BudgetControlDisabledMsg);
            exit(BudgetSnapshot."Validation Result");
        end;

        // Only validate G/L Account lines
        if GenJournalLine."Account Type" <> GenJournalLine."Account Type"::"G/L Account" then begin
            SetSkippedResult(BudgetSnapshot, 'Line is not a G/L Account type.');
            exit(BudgetSnapshot."Validation Result");
        end;

        GLAccountNo := GenJournalLine."Account No.";

        // Check if account is excluded
        if BudgetAccountMapper.IsAccountExcludedFromBudget(GLAccountNo) then begin
            SetSkippedResult(BudgetSnapshot, StrSubstNo(AccountExcludedMsg, GLAccountNo));
            exit(BudgetSnapshot."Validation Result");
        end;

        // Get amount (positive = expense/debit)
        Amount := GetGenJnlLineAmount(GenJournalLine);

        // Skip if amount is zero or negative (credit)
        if Amount <= 0 then begin
            SetSkippedResult(BudgetSnapshot, 'Line amount is zero or credit.');
            exit(BudgetSnapshot."Validation Result");
        end;

        // Build snapshot and validate
        exit(ValidateAmount(GLAccountNo, GenJournalLine."Posting Date", GenJournalLine."Dimension Set ID", Amount, BudgetSnapshot));
    end;

    /// <summary>
    /// Validates an amount against the budget for a specific account.
    /// </summary>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="PostingDate">The posting date.</param>
    /// <param name="DimensionSetID">The dimension set ID.</param>
    /// <param name="Amount">The amount to validate.</param>
    /// <param name="BudgetSnapshot">Returns the budget snapshot with validation result.</param>
    /// <returns>The validation result (Passed, Failed, Warning, Skipped).</returns>
    procedure ValidateAmount(GLAccountNo: Code[20]; PostingDate: Date; DimensionSetID: Integer; Amount: Decimal; var BudgetSnapshot: Record NGT_BudgetSnapshot): Enum NGT_BudgetValidationResult
    begin
        LoadSetup();

        // Build snapshot
        BudgetSnapshotHelper.BuildSnapshot(
            BudgetControlSetup."G/L Budget Name",
            GLAccountNo,
            PostingDate,
            DimensionSetID,
            Amount,
            BudgetSnapshot);

        // Check if any budget is allocated
        if BudgetSnapshot."Allocated Amount" = 0 then begin
            if BudgetControlSetup."Budget Failure Severity" = BudgetControlSetup."Budget Failure Severity"::Error then begin
                SetFailedResult(BudgetSnapshot, StrSubstNo(NoBudgetAllocatedMsg,
                    GLAccountNo, BudgetSnapshot."Period Start", BudgetSnapshot."Period End"));
            end else begin
                SetWarningResult(BudgetSnapshot, StrSubstNo(NoBudgetAllocatedMsg,
                    GLAccountNo, BudgetSnapshot."Period Start", BudgetSnapshot."Period End"));
            end;
            exit(BudgetSnapshot."Validation Result");
        end;

        // Check if budget is exceeded
        if BudgetSnapshot.IsBudgetExceeded() then begin
            case BudgetControlSetup."Budget Failure Severity" of
                BudgetControlSetup."Budget Failure Severity"::Error:
                    SetFailedResult(BudgetSnapshot, StrSubstNo(BudgetExceededErr,
                        GLAccountNo,
                        BudgetSnapshot."Available Amount",
                        BudgetSnapshot."Requested Amount",
                        BudgetSnapshot."Period Start",
                        BudgetSnapshot."Period End"));
                BudgetControlSetup."Budget Failure Severity"::Warning:
                    SetWarningResult(BudgetSnapshot, StrSubstNo(BudgetExceededWarningMsg,
                        GLAccountNo,
                        BudgetSnapshot."Available Amount",
                        BudgetSnapshot."Requested Amount"));
            end;
            exit(BudgetSnapshot."Validation Result");
        end;

        // Validation passed
        SetPassedResult(BudgetSnapshot, StrSubstNo(ValidationPassedMsg,
            BudgetSnapshot."Available Amount",
            BudgetSnapshot."Requested Amount"));

        exit(BudgetSnapshot."Validation Result");
    end;

    /// <summary>
    /// Checks if budget control is enabled.
    /// </summary>
    /// <returns>True if budget control is enabled; otherwise, false.</returns>
    procedure IsBudgetControlEnabled(): Boolean
    begin
        LoadSetup();
        exit(BudgetControlSetup."Enable Budget Control");
    end;

    /// <summary>
    /// Gets the current budget control setup.
    /// </summary>
    /// <param name="Setup">Returns the budget control setup record.</param>
    procedure GetBudgetControlSetup(var Setup: Record NGT_BudgetControlSetup)
    begin
        LoadSetup();
        Setup := BudgetControlSetup;
    end;

    #endregion

    #region Result Helpers

    local procedure SetPassedResult(var BudgetSnapshot: Record NGT_BudgetSnapshot; Message: Text[250])
    begin
        BudgetSnapshot."Validation Result" := BudgetSnapshot."Validation Result"::Passed;
        BudgetSnapshot."Validation Message" := Message;
    end;

    local procedure SetFailedResult(var BudgetSnapshot: Record NGT_BudgetSnapshot; Message: Text[250])
    begin
        BudgetSnapshot."Validation Result" := BudgetSnapshot."Validation Result"::Failed;
        BudgetSnapshot."Validation Message" := Message;
    end;

    local procedure SetWarningResult(var BudgetSnapshot: Record NGT_BudgetSnapshot; Message: Text[250])
    begin
        BudgetSnapshot."Validation Result" := BudgetSnapshot."Validation Result"::Warning;
        BudgetSnapshot."Validation Message" := Message;
    end;

    local procedure SetSkippedResult(var BudgetSnapshot: Record NGT_BudgetSnapshot; Message: Text[250])
    begin
        BudgetSnapshot.Init();
        BudgetSnapshot."Validation Result" := BudgetSnapshot."Validation Result"::Skipped;
        BudgetSnapshot."Validation Message" := Message;
    end;

    #endregion

    #region Amount Helpers

    local procedure GetPurchasePostingDate(PurchaseHeader: Record "Purchase Header"): Date
    begin
        if PurchaseHeader."Posting Date" <> 0D then
            exit(PurchaseHeader."Posting Date");

        exit(WorkDate());
    end;

    local procedure GetEffectiveBudgetDate(PurchaseHeader: Record "Purchase Header"; PurchaseLine: Record "Purchase Line"): Date
    begin
        // Use Budget Date override on line if set
        if PurchaseLine."NGT Budget Date" <> 0D then
            exit(PurchaseLine."NGT Budget Date");

        // Fall back to header posting date
        exit(GetPurchasePostingDate(PurchaseHeader));
    end;

    local procedure GetPurchaseLineAmount(PurchaseLine: Record "Purchase Line"): Decimal
    begin
        // Use Line Amount (excludes VAT based on setup)
        // For budget control, we typically use the amount excluding VAT
        exit(PurchaseLine."Line Amount");
    end;

    local procedure GetGenJnlLineAmount(GenJournalLine: Record "Gen. Journal Line"): Decimal
    begin
        // Debit = positive expense, Credit = negative
        if GenJournalLine."Debit Amount" <> 0 then
            exit(GenJournalLine."Debit Amount");

        if GenJournalLine.Amount > 0 then
            exit(GenJournalLine.Amount);

        exit(0);
    end;

    #endregion

    #region Setup

    local procedure LoadSetup()
    begin
        if SetupLoaded then
            exit;

        BudgetControlSetup.GetSetup();
        SetupLoaded := true;
    end;

    #endregion
}
