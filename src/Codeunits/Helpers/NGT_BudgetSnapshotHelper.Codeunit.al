/// <summary>
/// Helper codeunit for building budget snapshots with allocated amounts,
/// commitments, carry forward, and available budget calculations.
/// </summary>
codeunit 64603 NGT_BudgetSnapshotHelper
{
    Access = Public;

    var
        BudgetPeriodUtility: Codeunit NGT_BudgetPeriodUtility;
        BudgetDimensionUtility: Codeunit NGT_BudgetDimensionUtility;

    #region Public Methods

    /// <summary>
    /// Builds a complete budget snapshot for the given parameters.
    /// </summary>
    /// <param name="BudgetName">The G/L Budget Name.</param>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="PostingDate">The posting date for period calculation.</param>
    /// <param name="DimensionSetID">The dimension set ID for filtering.</param>
    /// <param name="RequestedAmount">The amount being requested/validated.</param>
    /// <param name="BudgetSnapshot">Returns the populated budget snapshot.</param>
    procedure BuildSnapshot(BudgetName: Code[10]; GLAccountNo: Code[20]; PostingDate: Date; DimensionSetID: Integer; RequestedAmount: Decimal; var BudgetSnapshot: Record NGT_BudgetSnapshot)
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        PeriodStart: Date;
        PeriodEnd: Date;
        GlobalDim1Filter: Code[20];
        GlobalDim2Filter: Code[20];
    begin
        BudgetControlSetup.GetSetup();

        // Calculate period
        BudgetPeriodUtility.GetBudgetPeriod(PostingDate, BudgetControlSetup."Budget Control Interval", PeriodStart, PeriodEnd);

        // Get dimension filters
        BudgetDimensionUtility.BuildBudgetDimensionFilters(DimensionSetID, GlobalDim1Filter, GlobalDim2Filter);

        // Build snapshot with calculated values
        BuildSnapshotWithFilters(
            BudgetName,
            GLAccountNo,
            PeriodStart,
            PeriodEnd,
            GlobalDim1Filter,
            GlobalDim2Filter,
            RequestedAmount,
            BudgetControlSetup,
            BudgetSnapshot);
    end;

    /// <summary>
    /// Builds a budget snapshot with explicit period and dimension filters.
    /// </summary>
    /// <param name="BudgetName">The G/L Budget Name.</param>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="PeriodStart">The period start date.</param>
    /// <param name="PeriodEnd">The period end date.</param>
    /// <param name="GlobalDim1Filter">The Global Dimension 1 filter value.</param>
    /// <param name="GlobalDim2Filter">The Global Dimension 2 filter value.</param>
    /// <param name="RequestedAmount">The amount being requested/validated.</param>
    /// <param name="BudgetControlSetup">The budget control setup record.</param>
    /// <param name="BudgetSnapshot">Returns the populated budget snapshot.</param>
    procedure BuildSnapshotWithFilters(BudgetName: Code[10]; GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20]; RequestedAmount: Decimal; BudgetControlSetup: Record NGT_BudgetControlSetup; var BudgetSnapshot: Record NGT_BudgetSnapshot)
    begin
        InitializeSnapshot(BudgetSnapshot, BudgetName, GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter);

        // Set requested amount
        BudgetSnapshot."Requested Amount" := RequestedAmount;

        // Calculate allocated from G/L Budget Entries
        BudgetSnapshot."Allocated Amount" := CalculateAllocatedBudget(
            BudgetName, GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter);

        // Calculate commitments from NGT_BudgetCommitmentEntry
        CalculateCommitments(
            GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            BudgetSnapshot."Pre-Encumbrance Amount",
            BudgetSnapshot."Encumbrance Amount",
            BudgetSnapshot."Adjustment Amount",
            BudgetSnapshot."Consumed Amount");

        // Calculate carry forward (virtual) if enabled
        if BudgetControlSetup."Budget Carry Forward" then
            BudgetSnapshot."Carry Forward Amount" := CalculateCarryForward(
                BudgetName, GLAccountNo, PeriodStart, GlobalDim1Filter, GlobalDim2Filter, BudgetControlSetup)
        else
            BudgetSnapshot."Carry Forward Amount" := 0;

        // Set inclusion flags based on setup
        BudgetSnapshot."Include Pre-Encumbrance" := true;
        BudgetSnapshot."Include Encumbrance" := true;

        // Calculate available
        BudgetSnapshot.CalculateAvailable();
    end;

    /// <summary>
    /// Calculates the allocated budget amount from G/L Budget Entries.
    /// </summary>
    /// <param name="BudgetName">The G/L Budget Name.</param>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="PeriodStart">The period start date.</param>
    /// <param name="PeriodEnd">The period end date.</param>
    /// <param name="GlobalDim1Filter">The Global Dimension 1 filter value.</param>
    /// <param name="GlobalDim2Filter">The Global Dimension 2 filter value.</param>
    /// <returns>The total allocated budget amount.</returns>
    procedure CalculateAllocatedBudget(BudgetName: Code[10]; GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20]): Decimal
    var
        GLBudgetEntry: Record "G/L Budget Entry";
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();

        GLBudgetEntry.SetRange("Budget Name", BudgetName);
        GLBudgetEntry.SetRange("G/L Account No.", GLAccountNo);
        GLBudgetEntry.SetRange(Date, PeriodStart, PeriodEnd);

        // Apply dimension filters only if not ignoring dimensions
        if not BudgetControlSetup."Ignore Dimension For Budget" then begin
            if GlobalDim1Filter <> '' then
                GLBudgetEntry.SetRange("Global Dimension 1 Code", GlobalDim1Filter);

            if GlobalDim2Filter <> '' then
                GLBudgetEntry.SetRange("Global Dimension 2 Code", GlobalDim2Filter);
        end;

        GLBudgetEntry.CalcSums(Amount);
        exit(GLBudgetEntry.Amount);
    end;

    /// <summary>
    /// Calculates the carry forward amount from previous periods.
    /// This is a virtual calculation - no posting is made.
    /// </summary>
    /// <param name="BudgetName">The G/L Budget Name.</param>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="CurrentPeriodStart">The current period start date.</param>
    /// <param name="GlobalDim1Filter">The Global Dimension 1 filter value.</param>
    /// <param name="GlobalDim2Filter">The Global Dimension 2 filter value.</param>
    /// <param name="BudgetControlSetup">The budget control setup record.</param>
    /// <returns>The carry forward amount from previous periods.</returns>
    procedure CalculateCarryForward(BudgetName: Code[10]; GLAccountNo: Code[20]; CurrentPeriodStart: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20]; BudgetControlSetup: Record NGT_BudgetControlSetup): Decimal
    var
        PreviousPeriodStart: Date;
        PreviousPeriodEnd: Date;
        FiscalYearStart: Date;
        PreviousAllocated: Decimal;
        PreviousConsumed: Decimal;
        PreviousPreEnc: Decimal;
        PreviousEnc: Decimal;
        PreviousAdj: Decimal;
        CarryForward: Decimal;
    begin
        // Skip if carry forward is not enabled
        if not BudgetControlSetup."Budget Carry Forward" then
            exit(0);

        // Carry forward only applies for Monthly and Quarterly intervals
        if BudgetControlSetup."Budget Control Interval" = BudgetControlSetup."Budget Control Interval"::Yearly then
            exit(0);

        // Get fiscal year start to limit carry forward calculation
        FiscalYearStart := BudgetPeriodUtility.GetFiscalYearStart(CurrentPeriodStart);

        // Don't carry forward if we're at the start of fiscal year
        if CurrentPeriodStart <= FiscalYearStart then
            exit(0);

        // Calculate previous period
        GetPreviousPeriod(CurrentPeriodStart, BudgetControlSetup."Budget Control Interval", PreviousPeriodStart, PreviousPeriodEnd);

        // Don't go before fiscal year
        if PreviousPeriodStart < FiscalYearStart then
            exit(0);

        // Get previous period amounts
        PreviousAllocated := CalculateAllocatedBudget(
            BudgetName, GLAccountNo, PreviousPeriodStart, PreviousPeriodEnd, GlobalDim1Filter, GlobalDim2Filter);

        CalculateCommitments(
            GLAccountNo, PreviousPeriodStart, PreviousPeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            PreviousPreEnc, PreviousEnc, PreviousAdj, PreviousConsumed);

        // Calculate carry forward: Allocated + Adjustments - Consumed
        // Note: Pre-Enc and Enc should have been released/converted by period end
        CarryForward := PreviousAllocated + PreviousAdj - PreviousConsumed;

        // Only carry forward positive amounts
        if CarryForward < 0 then
            CarryForward := 0;

        // Recursively add carry forward from earlier periods
        CarryForward += CalculateCarryForward(
            BudgetName, GLAccountNo, PreviousPeriodStart, GlobalDim1Filter, GlobalDim2Filter, BudgetControlSetup);

        exit(CarryForward);
    end;

    #endregion

    #region Commitment Calculations

    local procedure CalculateCommitments(GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20]; var PreEncAmount: Decimal; var EncAmount: Decimal; var AdjAmount: Decimal; var ConsumedAmount: Decimal)
    begin
        PreEncAmount := CalculateCommitmentByType(
            GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            "NGT_BudgetEntryType"::PreEncumbrance);

        EncAmount := CalculateCommitmentByType(
            GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            "NGT_BudgetEntryType"::Encumbrance);

        AdjAmount := CalculateCommitmentByType(
            GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            "NGT_BudgetEntryType"::Adjustment);

        ConsumedAmount := CalculateCommitmentByType(
            GLAccountNo, PeriodStart, PeriodEnd, GlobalDim1Filter, GlobalDim2Filter,
            "NGT_BudgetEntryType"::Consumption);
    end;

    local procedure CalculateCommitmentByType(GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20]; EntryType: Enum NGT_BudgetEntryType): Decimal
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();

        BudgetCommitmentEntry.SetRange("G/L Account No.", GLAccountNo);
        BudgetCommitmentEntry.SetRange("Posting Date", PeriodStart, PeriodEnd);
        BudgetCommitmentEntry.SetRange("Entry Type", EntryType);

        // Apply dimension filters only if not ignoring dimensions
        if not BudgetControlSetup."Ignore Dimension For Budget" then begin
            if GlobalDim1Filter <> '' then
                BudgetCommitmentEntry.SetRange("Global Dimension 1 Code", GlobalDim1Filter);

            if GlobalDim2Filter <> '' then
                BudgetCommitmentEntry.SetRange("Global Dimension 2 Code", GlobalDim2Filter);
        end;

        BudgetCommitmentEntry.CalcSums(Amount);
        exit(BudgetCommitmentEntry.Amount);
    end;

    #endregion

    #region Snapshot Initialization

    local procedure InitializeSnapshot(var BudgetSnapshot: Record NGT_BudgetSnapshot; BudgetName: Code[10]; GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date; GlobalDim1Filter: Code[20]; GlobalDim2Filter: Code[20])
    begin
        BudgetSnapshot.Init();
        BudgetSnapshot."Entry No." := GetNextEntryNo(BudgetSnapshot);
        BudgetSnapshot."Budget Name" := BudgetName;
        BudgetSnapshot."G/L Account No." := GLAccountNo;
        BudgetSnapshot."Period Start" := PeriodStart;
        BudgetSnapshot."Period End" := PeriodEnd;
        BudgetSnapshot."Global Dimension 1 Code" := GlobalDim1Filter;
        BudgetSnapshot."Global Dimension 2 Code" := GlobalDim2Filter;
        BudgetSnapshot."Allocated Amount" := 0;
        BudgetSnapshot."Pre-Encumbrance Amount" := 0;
        BudgetSnapshot."Encumbrance Amount" := 0;
        BudgetSnapshot."Adjustment Amount" := 0;
        BudgetSnapshot."Consumed Amount" := 0;
        BudgetSnapshot."Carry Forward Amount" := 0;
        BudgetSnapshot."Available Amount" := 0;
        BudgetSnapshot."Requested Amount" := 0;
        BudgetSnapshot."Validation Result" := BudgetSnapshot."Validation Result"::Passed;
        BudgetSnapshot."Validation Message" := '';
    end;

    local procedure GetNextEntryNo(var BudgetSnapshot: Record NGT_BudgetSnapshot): Integer
    var
        LastEntryNo: Integer;
    begin
        LastEntryNo := 0;
        if BudgetSnapshot.FindLast() then
            LastEntryNo := BudgetSnapshot."Entry No.";
        exit(LastEntryNo + 1);
    end;

    #endregion

    #region Period Helpers

    local procedure GetPreviousPeriod(CurrentPeriodStart: Date; Interval: Enum NGT_BudgetInterval; var PreviousPeriodStart: Date; var PreviousPeriodEnd: Date)
    begin
        case Interval of
            Interval::Monthly:
                begin
                    PreviousPeriodEnd := CurrentPeriodStart - 1;
                    PreviousPeriodStart := CalcDate('<-CM>', PreviousPeriodEnd);
                end;
            Interval::Quarterly:
                begin
                    PreviousPeriodEnd := CurrentPeriodStart - 1;
                    PreviousPeriodStart := CalcDate('<-CQ>', PreviousPeriodEnd);
                end;
            Interval::Yearly:
                begin
                    PreviousPeriodEnd := CurrentPeriodStart - 1;
                    PreviousPeriodStart := BudgetPeriodUtility.GetFiscalYearStart(PreviousPeriodEnd);
                end;
        end;
    end;

    #endregion
}
