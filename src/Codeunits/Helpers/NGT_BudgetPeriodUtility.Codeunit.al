/// <summary>
/// Utility codeunit for calculating budget periods based on date and interval.
/// Uses Accounting Period for fiscal year/quarter calculations with calendar fallback.
/// </summary>
codeunit 64600 NGT_BudgetPeriodUtility
{
    Access = Public;

    #region Public Methods

    /// <summary>
    /// Calculates the budget period start and end dates based on the given date and interval.
    /// </summary>
    /// <param name="BudgetDate">The date to calculate the period for.</param>
    /// <param name="Interval">The budget interval (Monthly, Quarterly, Yearly).</param>
    /// <param name="PeriodStart">Returns the calculated period start date.</param>
    /// <param name="PeriodEnd">Returns the calculated period end date.</param>
    procedure GetBudgetPeriod(BudgetDate: Date; Interval: Enum NGT_BudgetInterval; var PeriodStart: Date; var PeriodEnd: Date)
    begin
        case Interval of
            Interval::Monthly:
                GetMonthlyPeriod(BudgetDate, PeriodStart, PeriodEnd);
            Interval::Quarterly:
                GetQuarterlyPeriod(BudgetDate, PeriodStart, PeriodEnd);
            Interval::Yearly:
                GetYearlyPeriod(BudgetDate, PeriodStart, PeriodEnd);
        end;
    end;

    /// <summary>
    /// Gets the fiscal year start date for the given date.
    /// Falls back to calendar year if no accounting periods are defined.
    /// </summary>
    /// <param name="ForDate">The date to find the fiscal year start for.</param>
    /// <returns>The fiscal year start date.</returns>
    procedure GetFiscalYearStart(ForDate: Date): Date
    var
        AccountingPeriod: Record "Accounting Period";
    begin
        AccountingPeriod.SetRange("New Fiscal Year", true);
        AccountingPeriod.SetFilter("Starting Date", '<=%1', ForDate);
        if AccountingPeriod.FindLast() then
            exit(AccountingPeriod."Starting Date");

        // Fallback to calendar year
        exit(CalcDate('<-CY>', ForDate));
    end;

    /// <summary>
    /// Gets the fiscal year end date for the given date.
    /// Falls back to calendar year if no accounting periods are defined.
    /// </summary>
    /// <param name="ForDate">The date to find the fiscal year end for.</param>
    /// <returns>The fiscal year end date.</returns>
    procedure GetFiscalYearEnd(ForDate: Date): Date
    var
        AccountingPeriod: Record "Accounting Period";
        FiscalYearStart: Date;
    begin
        FiscalYearStart := GetFiscalYearStart(ForDate);

        AccountingPeriod.SetRange("New Fiscal Year", true);
        AccountingPeriod.SetFilter("Starting Date", '>%1', FiscalYearStart);
        if AccountingPeriod.FindFirst() then
            exit(AccountingPeriod."Starting Date" - 1);

        // Fallback to calendar year end
        exit(CalcDate('<CY>', ForDate));
    end;

    /// <summary>
    /// Checks if accounting periods are properly configured.
    /// </summary>
    /// <returns>True if accounting periods exist; otherwise, false.</returns>
    procedure HasAccountingPeriods(): Boolean
    var
        AccountingPeriod: Record "Accounting Period";
    begin
        AccountingPeriod.SetRange("New Fiscal Year", true);
        exit(not AccountingPeriod.IsEmpty());
    end;

    #endregion

    #region Monthly Period

    local procedure GetMonthlyPeriod(BudgetDate: Date; var PeriodStart: Date; var PeriodEnd: Date)
    var
        AccountingPeriod: Record "Accounting Period";
    begin
        // Try to use accounting period
        if TryGetAccountingPeriod(BudgetDate, AccountingPeriod) then begin
            PeriodStart := AccountingPeriod."Starting Date";
            PeriodEnd := GetAccountingPeriodEnd(AccountingPeriod);
        end else begin
            // Fallback to calendar month
            PeriodStart := CalcDate('<-CM>', BudgetDate);
            PeriodEnd := CalcDate('<CM>', BudgetDate);
        end;
    end;

    local procedure TryGetAccountingPeriod(ForDate: Date; var AccountingPeriod: Record "Accounting Period"): Boolean
    begin
        AccountingPeriod.SetFilter("Starting Date", '<=%1', ForDate);
        if AccountingPeriod.FindLast() then
            exit(true);
        exit(false);
    end;

    local procedure GetAccountingPeriodEnd(var CurrentPeriod: Record "Accounting Period"): Date
    var
        NextPeriod: Record "Accounting Period";
    begin
        NextPeriod.SetFilter("Starting Date", '>%1', CurrentPeriod."Starting Date");
        if NextPeriod.FindFirst() then
            exit(NextPeriod."Starting Date" - 1);

        // Fallback: end of month
        exit(CalcDate('<CM>', CurrentPeriod."Starting Date"));
    end;

    #endregion

    #region Quarterly Period

    local procedure GetQuarterlyPeriod(BudgetDate: Date; var PeriodStart: Date; var PeriodEnd: Date)
    var
        FiscalYearStart: Date;
        QuarterNumber: Integer;
    begin
        FiscalYearStart := GetFiscalYearStart(BudgetDate);

        if HasAccountingPeriods() then
            GetFiscalQuarterPeriod(BudgetDate, FiscalYearStart, PeriodStart, PeriodEnd)
        else
            GetCalendarQuarterPeriod(BudgetDate, PeriodStart, PeriodEnd);
    end;

    local procedure GetFiscalQuarterPeriod(BudgetDate: Date; FiscalYearStart: Date; var PeriodStart: Date; var PeriodEnd: Date)
    var
        AccountingPeriod: Record "Accounting Period";
        QuarterStartPeriod: Integer;
        PeriodCount: Integer;
        QuarterNumber: Integer;
    begin
        // Count periods from fiscal year start to current date
        AccountingPeriod.SetRange("Starting Date", FiscalYearStart, BudgetDate);
        PeriodCount := AccountingPeriod.Count();

        // Determine quarter (assuming 3 periods per quarter)
        QuarterNumber := ((PeriodCount - 1) div 3) + 1;
        QuarterStartPeriod := ((QuarterNumber - 1) * 3) + 1;

        // Get quarter start
        AccountingPeriod.SetFilter("Starting Date", '>=%1', FiscalYearStart);
        if AccountingPeriod.FindSet() then begin
            PeriodCount := 1;
            repeat
                if PeriodCount = QuarterStartPeriod then begin
                    PeriodStart := AccountingPeriod."Starting Date";
                    break;
                end;
                PeriodCount += 1;
            until AccountingPeriod.Next() = 0;
        end;

        // Get quarter end (3 periods after start)
        PeriodEnd := GetQuarterEndFromStart(PeriodStart);
    end;

    local procedure GetQuarterEndFromStart(QuarterStart: Date): Date
    var
        AccountingPeriod: Record "Accounting Period";
        PeriodCount: Integer;
    begin
        AccountingPeriod.SetFilter("Starting Date", '>=%1', QuarterStart);
        if AccountingPeriod.FindSet() then begin
            PeriodCount := 0;
            repeat
                PeriodCount += 1;
                if PeriodCount = 3 then begin
                    exit(GetAccountingPeriodEnd(AccountingPeriod));
                end;
            until AccountingPeriod.Next() = 0;

            // Less than 3 periods, return last found
            exit(GetAccountingPeriodEnd(AccountingPeriod));
        end;

        // Fallback
        exit(CalcDate('<CQ>', QuarterStart));
    end;

    local procedure GetCalendarQuarterPeriod(BudgetDate: Date; var PeriodStart: Date; var PeriodEnd: Date)
    begin
        PeriodStart := CalcDate('<-CQ>', BudgetDate);
        PeriodEnd := CalcDate('<CQ>', BudgetDate);
    end;

    #endregion

    #region Yearly Period

    local procedure GetYearlyPeriod(BudgetDate: Date; var PeriodStart: Date; var PeriodEnd: Date)
    begin
        PeriodStart := GetFiscalYearStart(BudgetDate);
        PeriodEnd := GetFiscalYearEnd(BudgetDate);
    end;

    #endregion
}
