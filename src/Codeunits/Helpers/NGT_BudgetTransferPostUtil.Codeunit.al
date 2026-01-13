/// <summary>
/// Posting utility for budget transfer journal lines.
/// Handles validation, source availability check, and G/L Budget Entry creation.
/// </summary>
codeunit 64605 NGT_BudgetTransferPostUtil
{
    Access = Public;

    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        SetupLoaded: Boolean;

        // Error messages
        NothingToRegisterErr: Label 'There are no approved lines to register in batch %1.', Comment = '%1=Batch Name';
        SourceInsufficientErr: Label 'Line %1: Insufficient budget at source. Available: %2, Transfer Amount: %3.', Comment = '%1=Line No., %2=Available, %3=Amount';
        NotApprovedErr: Label 'Line %1: Only approved lines can be registered.', Comment = '%1=Line No.';
        BatchAmountExceededErr: Label 'Batch total %1 exceeds the maximum allowed %2.', Comment = '%1=Total, %2=Max';
        RegisterSuccessMsg: Label '%1 transfer line(s) registered successfully.', Comment = '%1=Count';

    #region Public Methods

    /// <summary>
    /// Registers all approved lines in a batch to the G/L Budget.
    /// </summary>
    /// <param name="TemplateName">The template name.</param>
    /// <param name="BatchName">The batch name to register.</param>
    procedure RegisterBatch(TemplateName: Code[10]; BatchName: Code[10])
    var
        TransferJnlLine: Record NGT_BudgetTransferJnlLine;
        JnlBatch: Record NGT_BudgetJournalBatch;
        RegisteredCount: Integer;
    begin
        LoadSetup();

        // Get batch and validate access
        if JnlBatch.Get(TemplateName, BatchName) then
            JnlBatch.ValidateUserAccess();

        // Get only approved lines to register
        TransferJnlLine.SetRange("Journal Template Name", TemplateName);
        TransferJnlLine.SetRange("Batch Name", BatchName);
        TransferJnlLine.SetRange(Status, TransferJnlLine.Status::Approved);

        if TransferJnlLine.IsEmpty() then
            Error(NothingToRegisterErr, BatchName);

        // Validate batch totals
        ValidateBatchTotals(TransferJnlLine, JnlBatch);

        // Register each approved line
        if TransferJnlLine.FindSet() then
            repeat
                if RegisterLine(TransferJnlLine) then
                    RegisteredCount += 1;
            until TransferJnlLine.Next() = 0;

        if RegisteredCount > 0 then
            Message(RegisterSuccessMsg, RegisteredCount);
    end;

    /// <summary>
    /// Registers a single approved transfer journal line.
    /// </summary>
    /// <param name="TransferJnlLine">The line to register.</param>
    /// <returns>True if registered successfully; otherwise, false.</returns>
    procedure RegisterLine(var TransferJnlLine: Record NGT_BudgetTransferJnlLine): Boolean
    begin
        // Only approved lines can be registered
        if TransferJnlLine.Status <> TransferJnlLine.Status::Approved then
            Error(NotApprovedErr, TransferJnlLine."Line No.");

        // Validate line
        TransferJnlLine.ValidateForPosting();

        // Check source availability
        ValidateSourceAvailability(TransferJnlLine);

        // Create budget entries
        CreateBudgetEntries(TransferJnlLine);

        // Create adjustment entries in commitment table
        CreateCommitmentEntries(TransferJnlLine);

        // Mark as registered (posted)
        TransferJnlLine.Status := TransferJnlLine.Status::Posted;
        TransferJnlLine.Modify(true);

        exit(true);
    end;

    /// <summary>
    /// Validates that sufficient budget is available at source.
    /// </summary>
    /// <param name="TransferJnlLine">The transfer line to validate.</param>
    procedure ValidateSourceAvailability(TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        AvailableAmount: Decimal;
    begin
        LoadSetup();

        // Build snapshot for source
        BudgetSnapshotHelper.BuildSnapshotWithFilters(
            BudgetControlSetup."G/L Budget Name",
            TransferJnlLine."From G/L Account No.",
            CalcDate('<-CY>', TransferJnlLine."Posting Date"),
            CalcDate('<CY>', TransferJnlLine."Posting Date"),
            TransferJnlLine."From Global Dim 1 Code",
            TransferJnlLine."From Global Dim 2 Code",
            0,
            BudgetControlSetup,
            BudgetSnapshot);

        AvailableAmount := BudgetSnapshot."Available Amount";

        // Update line with current availability
        TransferJnlLine."Source Available" := AvailableAmount;
        TransferJnlLine.Modify(false);

        // Check if transfer would make source negative
        if TransferJnlLine.Amount > AvailableAmount then
            Error(SourceInsufficientErr,
                TransferJnlLine."Line No.",
                AvailableAmount,
                TransferJnlLine.Amount);
    end;

    #endregion

    #region Private Methods

    local procedure LoadSetup()
    begin
        if SetupLoaded then
            exit;

        BudgetControlSetup.GetSetup();
        SetupLoaded := true;
    end;

    local procedure ValidateBatchTotals(var TransferJnlLine: Record NGT_BudgetTransferJnlLine; JnlBatch: Record NGT_BudgetJournalBatch)
    var
        TotalAmount: Decimal;
        MaxBatchAmount: Decimal;
    begin
        MaxBatchAmount := JnlBatch.GetEffectiveMaxBatchAmount();
        if MaxBatchAmount = 0 then
            exit;

        TransferJnlLine.CalcSums(Amount);
        TotalAmount := TransferJnlLine.Amount;

        if TotalAmount > MaxBatchAmount then
            Error(BatchAmountExceededErr, TotalAmount, MaxBatchAmount);
    end;

    local procedure CreateBudgetEntries(TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        GLBudgetEntry: Record "G/L Budget Entry";
        GLBudgetName: Record "G/L Budget Name";
        NextEntryNo: Integer;
    begin
        LoadSetup();

        if not GLBudgetName.Get(BudgetControlSetup."G/L Budget Name") then
            BudgetControlSetup.FieldError("G/L Budget Name");

        // Get next entry no
        GLBudgetEntry.LockTable();
        if GLBudgetEntry.FindLast() then
            NextEntryNo := GLBudgetEntry."Entry No." + 1
        else
            NextEntryNo := 1;

        // Create negative entry for source (decrease budget)
        GLBudgetEntry.Init();
        GLBudgetEntry."Entry No." := NextEntryNo;
        GLBudgetEntry."Budget Name" := BudgetControlSetup."G/L Budget Name";
        GLBudgetEntry."G/L Account No." := TransferJnlLine."From G/L Account No.";
        GLBudgetEntry.Date := TransferJnlLine."Posting Date";
        GLBudgetEntry.Amount := -TransferJnlLine.Amount;
        GLBudgetEntry."Global Dimension 1 Code" := TransferJnlLine."From Global Dim 1 Code";
        GLBudgetEntry."Global Dimension 2 Code" := TransferJnlLine."From Global Dim 2 Code";
        GLBudgetEntry.Description := CopyStr(
            StrSubstNo('Transfer to %1: %2',
                TransferJnlLine."To G/L Account No.",
                TransferJnlLine.Description),
            1, MaxStrLen(GLBudgetEntry.Description));
        GLBudgetEntry."User ID" := CopyStr(UserId(), 1, MaxStrLen(GLBudgetEntry."User ID"));
        GLBudgetEntry.Insert(true);

        NextEntryNo += 1;

        // Create positive entry for destination (increase budget)
        GLBudgetEntry.Init();
        GLBudgetEntry."Entry No." := NextEntryNo;
        GLBudgetEntry."Budget Name" := BudgetControlSetup."G/L Budget Name";
        GLBudgetEntry."G/L Account No." := TransferJnlLine."To G/L Account No.";
        GLBudgetEntry.Date := TransferJnlLine."Posting Date";
        GLBudgetEntry.Amount := TransferJnlLine.Amount;
        GLBudgetEntry."Global Dimension 1 Code" := TransferJnlLine."To Global Dim 1 Code";
        GLBudgetEntry."Global Dimension 2 Code" := TransferJnlLine."To Global Dim 2 Code";
        GLBudgetEntry.Description := CopyStr(
            StrSubstNo('Transfer from %1: %2',
                TransferJnlLine."From G/L Account No.",
                TransferJnlLine.Description),
            1, MaxStrLen(GLBudgetEntry.Description));
        GLBudgetEntry."User ID" := CopyStr(UserId(), 1, MaxStrLen(GLBudgetEntry."User ID"));
        GLBudgetEntry.Insert(true);
    end;

    local procedure CreateCommitmentEntries(TransferJnlLine: Record NGT_BudgetTransferJnlLine)
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        // Create adjustment entry for source (negative)
        BudgetCommitmentEntry.CreateEntry(
            "NGT_BudgetEntryType"::Adjustment,
            TransferJnlLine."From G/L Account No.",
            TransferJnlLine."Posting Date",
            -TransferJnlLine.Amount,
            0, // No dimension set, using global dims directly
            SourceType::" ",
            TransferJnlLine."Document No.",
            TransferJnlLine."Line No.",
            CopyStr('Budget Transfer Out: ' + TransferJnlLine.Description, 1, 100));

        // Create adjustment entry for destination (positive)
        BudgetCommitmentEntry.CreateEntry(
            "NGT_BudgetEntryType"::Adjustment,
            TransferJnlLine."To G/L Account No.",
            TransferJnlLine."Posting Date",
            TransferJnlLine.Amount,
            0,
            SourceType::" ",
            TransferJnlLine."Document No.",
            TransferJnlLine."Line No.",
            CopyStr('Budget Transfer In: ' + TransferJnlLine.Description, 1, 100));
    end;

    #endregion
}
