/// <summary>
/// Posting utility for budget revision journal lines.
/// Handles validation and G/L Budget Entry creation for budget adjustments.
/// </summary>
codeunit 64606 NGT_BudgetRevisionPostUtil
{
    Access = Public;

    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        SetupLoaded: Boolean;

        // Error messages
        NothingToRegisterErr: Label 'There are no approved lines to register in batch %1.', Comment = '%1=Batch Name';
        NotApprovedErr: Label 'Line %1: Only approved lines can be registered.', Comment = '%1=Line No.';
        NegativeBudgetErr: Label 'Line %1: This revision would result in negative budget. Current: %2, Revision: %3.', Comment = '%1=Line No., %2=Current, %3=Revision';
        BatchAmountExceededErr: Label 'Batch total %1 exceeds the maximum allowed %2.', Comment = '%1=Total, %2=Max';
        RegisterSuccessMsg: Label '%1 revision line(s) registered successfully.', Comment = '%1=Count';

    #region Public Methods

    /// <summary>
    /// Registers all approved lines in a batch to the G/L Budget.
    /// </summary>
    /// <param name="TemplateName">The template name.</param>
    /// <param name="BatchName">The batch name to register.</param>
    procedure RegisterBatch(TemplateName: Code[10]; BatchName: Code[10])
    var
        RevisionJnlLine: Record NGT_BudgetRevisionJnlLine;
        JnlBatch: Record NGT_BudgetJournalBatch;
        RegisteredCount: Integer;
    begin
        LoadSetup();

        // Get batch and validate access
        if JnlBatch.Get(TemplateName, BatchName) then
            JnlBatch.ValidateUserAccess();

        // Get only approved lines to register
        RevisionJnlLine.SetRange("Journal Template Name", TemplateName);
        RevisionJnlLine.SetRange("Batch Name", BatchName);
        RevisionJnlLine.SetRange(Status, RevisionJnlLine.Status::Approved);

        if RevisionJnlLine.IsEmpty() then
            Error(NothingToRegisterErr, BatchName);

        // Validate batch totals
        ValidateBatchTotals(RevisionJnlLine, JnlBatch);

        // Register each approved line
        if RevisionJnlLine.FindSet() then
            repeat
                if RegisterLine(RevisionJnlLine) then
                    RegisteredCount += 1;
            until RevisionJnlLine.Next() = 0;

        if RegisteredCount > 0 then
            Message(RegisterSuccessMsg, RegisteredCount);
    end;

    /// <summary>
    /// Registers a single approved revision journal line.
    /// </summary>
    /// <param name="RevisionJnlLine">The line to register.</param>
    /// <returns>True if registered successfully; otherwise, false.</returns>
    procedure RegisterLine(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine): Boolean
    begin
        // Only approved lines can be registered
        if RevisionJnlLine.Status <> RevisionJnlLine.Status::Approved then
            Error(NotApprovedErr, RevisionJnlLine."Line No.");

        // Refresh current budget
        RevisionJnlLine.RefreshCurrentBudget();

        // Validate line
        RevisionJnlLine.ValidateForPosting();

        // Validate won't cause negative budget
        if RevisionJnlLine.Amount < 0 then
            ValidateNonNegativeBudget(RevisionJnlLine);

        // Create budget entry
        CreateBudgetEntry(RevisionJnlLine);

        // Create adjustment entry in commitment table
        CreateCommitmentEntry(RevisionJnlLine);

        // Mark as registered (posted)
        RevisionJnlLine.Status := RevisionJnlLine.Status::Posted;
        RevisionJnlLine.Modify(true);

        exit(true);
    end;

    /// <summary>
    /// Validates that a negative revision won't result in negative budget.
    /// </summary>
    /// <param name="RevisionJnlLine">The revision line to validate.</param>
    procedure ValidateNonNegativeBudget(RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    begin
        if RevisionJnlLine."New Budget" < 0 then
            Error(NegativeBudgetErr,
                RevisionJnlLine."Line No.",
                RevisionJnlLine."Current Budget",
                RevisionJnlLine.Amount);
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

    local procedure ValidateBatchTotals(var RevisionJnlLine: Record NGT_BudgetRevisionJnlLine; JnlBatch: Record NGT_BudgetJournalBatch)
    var
        TotalAmount: Decimal;
        MaxBatchAmount: Decimal;
    begin
        MaxBatchAmount := JnlBatch.GetEffectiveMaxBatchAmount();
        if MaxBatchAmount = 0 then
            exit;

        RevisionJnlLine.CalcSums(Amount);
        TotalAmount := Abs(RevisionJnlLine.Amount);

        if TotalAmount > MaxBatchAmount then
            Error(BatchAmountExceededErr, TotalAmount, MaxBatchAmount);
    end;

    local procedure CreateBudgetEntry(RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        GLBudgetEntry: Record "G/L Budget Entry";
        GLBudgetName: Record "G/L Budget Name";
        NextEntryNo: Integer;
        RevisionTypeText: Text;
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

        // Determine revision type text
        if RevisionJnlLine.Amount >= 0 then
            RevisionTypeText := 'Increase'
        else
            RevisionTypeText := 'Decrease';

        // Create budget entry
        GLBudgetEntry.Init();
        GLBudgetEntry."Entry No." := NextEntryNo;
        GLBudgetEntry."Budget Name" := BudgetControlSetup."G/L Budget Name";
        GLBudgetEntry."G/L Account No." := RevisionJnlLine."G/L Account No.";
        GLBudgetEntry.Date := RevisionJnlLine."Posting Date";
        GLBudgetEntry.Amount := RevisionJnlLine.Amount;
        GLBudgetEntry."Global Dimension 1 Code" := RevisionJnlLine."Global Dimension 1 Code";
        GLBudgetEntry."Global Dimension 2 Code" := RevisionJnlLine."Global Dimension 2 Code";
        GLBudgetEntry.Description := CopyStr(
            StrSubstNo('Budget %1: %2', RevisionTypeText, RevisionJnlLine.Description),
            1, MaxStrLen(GLBudgetEntry.Description));
        GLBudgetEntry."User ID" := CopyStr(UserId(), 1, MaxStrLen(GLBudgetEntry."User ID"));
        GLBudgetEntry.Insert(true);
    end;

    local procedure CreateCommitmentEntry(RevisionJnlLine: Record NGT_BudgetRevisionJnlLine)
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
        RevisionTypeText: Text;
    begin
        if RevisionJnlLine.Amount >= 0 then
            RevisionTypeText := 'Increase'
        else
            RevisionTypeText := 'Decrease';

        BudgetCommitmentEntry.CreateEntry(
            "NGT_BudgetEntryType"::Adjustment,
            RevisionJnlLine."G/L Account No.",
            RevisionJnlLine."Posting Date",
            RevisionJnlLine.Amount,
            0, // No dimension set
            SourceType::" ",
            RevisionJnlLine."Document No.",
            RevisionJnlLine."Line No.",
            CopyStr('Budget Revision ' + RevisionTypeText + ': ' + RevisionJnlLine.Description, 1, 100));
    end;

    #endregion
}
