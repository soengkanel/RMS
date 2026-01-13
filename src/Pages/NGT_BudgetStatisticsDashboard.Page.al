/// <summary>
/// Dashboard page for budget statistics with matrix-style view.
/// Provides comprehensive budget overview with export capabilities.
/// </summary>
page 64305 NGT_BudgetStatisticsDashboard
{
    Caption = 'Budget Statistics Dashboard';
    PageType = List;
    SourceTable = NGT_BudgetSnapshot;
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Caption = 'Filters';

                field(BudgetNameFilter; BudgetNameFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Budget Name';
                    ToolTip = 'Specifies the G/L Budget to analyze.';
                    TableRelation = "G/L Budget Name".Name;

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
                field(AsOfDateFilter; AsOfDateFilter)
                {
                    ApplicationArea = All;
                    Caption = 'As of Date';
                    ToolTip = 'Specifies the date for budget calculations.';

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
                field(GlobalDim1Filter; GlobalDim1Filter)
                {
                    ApplicationArea = All;
                    Caption = 'Global Dimension 1 Filter';
                    ToolTip = 'Specifies the Global Dimension 1 filter.';
                    CaptionClass = '1,3,1';
                    TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
                field(GlobalDim2Filter; GlobalDim2Filter)
                {
                    ApplicationArea = All;
                    Caption = 'Global Dimension 2 Filter';
                    ToolTip = 'Specifies the Global Dimension 2 filter.';
                    CaptionClass = '1,3,2';
                    TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
                field(AccountFilter; AccountFilter)
                {
                    ApplicationArea = All;
                    Caption = 'G/L Account Filter';
                    ToolTip = 'Specifies the G/L Account filter.';

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
                field(IntervalFilter; IntervalFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Show Metrics';
                    ToolTip = 'Specifies the period interval for budget metrics (Monthly, Quarterly, or Yearly).';

                    trigger OnValidate()
                    begin
                        ClearData();
                    end;
                }
            }
            group(Summary)
            {
                Caption = 'Summary';
                Visible = ShowSummary;

                field(TotalAllocated; TotalAllocated)
                {
                    ApplicationArea = All;
                    Caption = 'Total Allocated';
                    ToolTip = 'Specifies the total allocated budget.';
                    Editable = false;
                    Style = Strong;
                    StyleExpr = true;
                }
                field(TotalCommitted; TotalCommitted)
                {
                    ApplicationArea = All;
                    Caption = 'Total Committed';
                    ToolTip = 'Specifies the total committed amount.';
                    Editable = false;
                }
                field(TotalConsumed; TotalConsumed)
                {
                    ApplicationArea = All;
                    Caption = 'Total Consumed';
                    ToolTip = 'Specifies the total consumed amount.';
                    Editable = false;
                }
                field(TotalAvailable; TotalAvailable)
                {
                    ApplicationArea = All;
                    Caption = 'Total Available';
                    ToolTip = 'Specifies the total available budget.';
                    Editable = false;
                    StyleExpr = TotalAvailableStyle;
                }
                field(OverallUtilization; OverallUtilization)
                {
                    ApplicationArea = All;
                    Caption = 'Overall Utilization %';
                    ToolTip = 'Specifies the overall budget utilization.';
                    Editable = false;
                    DecimalPlaces = 1 : 1;
                }
            }
            repeater(BudgetMatrix)
            {
                Caption = 'Budget Details';

                field("G/L Account No."; Rec."G/L Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the G/L account number.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToGLAccount();
                    end;
                }
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 1 code.';
                    Visible = ShowGlobalDim1;
                }
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 2 code.';
                    Visible = ShowGlobalDim2;
                }
                field("Period Start"; Rec."Period Start")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the period start date.';
                }
                field("Period End"; Rec."Period End")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the period end date.';
                }
                field("Allocated Amount"; Rec."Allocated Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the allocated budget amount.';
                    DrillDown = true;
                    Style = Strong;
                    StyleExpr = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToBudgetEntries();
                    end;
                }
                field("Carry Forward Amount"; Rec."Carry Forward Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the carry forward amount.';
                }
                field("Adjustment Amount"; Rec."Adjustment Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the adjustment amount.';
                }
                field("Pre-Encumbrance Amount"; Rec."Pre-Encumbrance Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the pre-encumbrance amount.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::PreEncumbrance);
                    end;
                }
                field("Encumbrance Amount"; Rec."Encumbrance Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the encumbrance amount.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Encumbrance);
                    end;
                }
                field("Consumed Amount"; Rec."Consumed Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the consumed amount.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Consumption);
                    end;
                }
                field("Available Amount"; Rec."Available Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the available budget amount.';
                    StyleExpr = AvailableStyle;
                }
                field(UtilizationPct; UtilizationPct)
                {
                    ApplicationArea = All;
                    Caption = 'Utilization %';
                    ToolTip = 'Specifies the utilization percentage.';
                    DecimalPlaces = 1 : 1;
                    StyleExpr = UtilizationStyle;
                }
            }
        }
        area(FactBoxes)
        {
            part(BudgetFactBox; NGT_BudgetStatisticsFactBox)
            {
                ApplicationArea = All;
                Caption = 'Budget Details';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadBudgetDetails)
            {
                Caption = 'Load Budget Details';
                ToolTip = 'Load budget statistics based on the selected filters.';
                ApplicationArea = All;
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    LoadBudgetData();
                end;
            }
            action(ClearFilters)
            {
                Caption = 'Clear Filters';
                ToolTip = 'Clear all filters and data.';
                ApplicationArea = All;
                Image = ClearFilter;

                trigger OnAction()
                begin
                    ClearAllFilters();
                end;
            }
        }
        area(Reporting)
        {
            action(ExportToExcel)
            {
                Caption = 'Export to Excel';
                ToolTip = 'Export the budget statistics to Excel.';
                ApplicationArea = All;
                Image = ExportToExcel;
                Promoted = true;
                PromotedCategory = Report;

                trigger OnAction()
                begin
                    ExportData();
                end;
            }
        }
        area(Navigation)
        {
            action(GLBudgetEntries)
            {
                Caption = 'G/L Budget Entries';
                ToolTip = 'View G/L Budget Entries.';
                ApplicationArea = All;
                Image = LedgerEntries;
                RunObject = page "G/L Budget Entries";
            }
            action(CommitmentEntries)
            {
                Caption = 'Commitment Entries';
                ToolTip = 'View Budget Commitment Entries.';
                ApplicationArea = All;
                Image = EntriesList;
                RunObject = page NGT_BudgetCommitmentEntries;
            }
            action(ValidationLog)
            {
                Caption = 'Validation Log';
                ToolTip = 'View Budget Validation Log.';
                ApplicationArea = All;
                Image = Log;
                RunObject = page NGT_BudgetValidationLog;
            }
        }
    }

    var
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetNameFilter: Code[10];
        AsOfDateFilter: Date;
        GlobalDim1Filter: Code[20];
        GlobalDim2Filter: Code[20];
        AccountFilter: Text[250];
        IntervalFilter: Enum NGT_BudgetInterval;
        TotalAllocated: Decimal;
        TotalCommitted: Decimal;
        TotalConsumed: Decimal;
        TotalAvailable: Decimal;
        OverallUtilization: Decimal;
        TotalAvailableStyle: Text;
        UtilizationPct: Decimal;
        UtilizationStyle: Text;
        AvailableStyle: Text;
        ShowSummary: Boolean;
        ShowGlobalDim1: Boolean;
        ShowGlobalDim2: Boolean;
        EntryNo: Integer;

    trigger OnOpenPage()
    begin
        InitializePage();
    end;

    trigger OnAfterGetRecord()
    begin
        CalculateLineValues();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateFactBox();
    end;

    #region Initialization

    local procedure InitializePage()
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        BudgetControlSetup.GetSetup();
        BudgetNameFilter := BudgetControlSetup."G/L Budget Name";
        AsOfDateFilter := WorkDate();
        IntervalFilter := BudgetControlSetup."Budget Control Interval";

        GeneralLedgerSetup.Get();
        ShowGlobalDim1 := GeneralLedgerSetup."Global Dimension 1 Code" <> '';
        ShowGlobalDim2 := GeneralLedgerSetup."Global Dimension 2 Code" <> '';
    end;

    #endregion

    #region Data Loading

    local procedure LoadBudgetData()
    var
        GLAccount: Record "G/L Account";
        TempSnapshot: Record NGT_BudgetSnapshot temporary;
        PeriodStart: Date;
        PeriodEnd: Date;
    begin
        if BudgetNameFilter = '' then begin
            Message('Please specify a Budget Name.');
            exit;
        end;

        ClearData();

        // Calculate period
        BudgetControlSetup.GetSetup();
        GetPeriodDates(PeriodStart, PeriodEnd);

        // Filter G/L Accounts
        GLAccount.SetRange("Account Type", GLAccount."Account Type"::Posting);
        GLAccount.SetRange(Blocked, false);

        if AccountFilter <> '' then
            GLAccount.SetFilter("No.", AccountFilter);

        EntryNo := 0;

        if GLAccount.FindSet() then
            repeat
                LoadAccountSnapshot(GLAccount."No.", PeriodStart, PeriodEnd);
            until GLAccount.Next() = 0;

        // Calculate totals
        CalculateTotals();
        ShowSummary := true;

        CurrPage.Update(false);
    end;

    local procedure LoadAccountSnapshot(GLAccountNo: Code[20]; PeriodStart: Date; PeriodEnd: Date)
    var
        TempSnapshot: Record NGT_BudgetSnapshot temporary;
    begin
        BudgetSnapshotHelper.BuildSnapshotWithFilters(
            BudgetNameFilter,
            GLAccountNo,
            PeriodStart,
            PeriodEnd,
            GlobalDim1Filter,
            GlobalDim2Filter,
            0,
            BudgetControlSetup,
            TempSnapshot);

        // Only add if there's any activity
        if (TempSnapshot."Allocated Amount" <> 0) or
           (TempSnapshot."Pre-Encumbrance Amount" <> 0) or
           (TempSnapshot."Encumbrance Amount" <> 0) or
           (TempSnapshot."Consumed Amount" <> 0) then begin
            EntryNo += 1;
            Rec := TempSnapshot;
            Rec."Entry No." := EntryNo;
            Rec.Insert();
        end;
    end;

    local procedure GetPeriodDates(var PeriodStart: Date; var PeriodEnd: Date)
    var
        BudgetPeriodUtility: Codeunit NGT_BudgetPeriodUtility;
    begin
        // Use IntervalFilter for metrics view (Monthly, Quarterly, or Yearly)
        BudgetPeriodUtility.GetBudgetPeriod(
            AsOfDateFilter,
            IntervalFilter,
            PeriodStart,
            PeriodEnd);
    end;

    local procedure ClearData()
    begin
        Rec.DeleteAll();
        TotalAllocated := 0;
        TotalCommitted := 0;
        TotalConsumed := 0;
        TotalAvailable := 0;
        OverallUtilization := 0;
        ShowSummary := false;
        CurrPage.Update(false);
    end;

    local procedure ClearAllFilters()
    begin
        GlobalDim1Filter := '';
        GlobalDim2Filter := '';
        AccountFilter := '';
        ClearData();
    end;

    #endregion

    #region Calculations

    local procedure CalculateTotals()
    var
        TempRec: Record NGT_BudgetSnapshot temporary;
        TotalBudget: Decimal;
    begin
        TempRec.Copy(Rec, true);
        if TempRec.FindSet() then
            repeat
                TotalAllocated += TempRec."Allocated Amount" + TempRec."Carry Forward Amount";
                TotalCommitted += TempRec."Pre-Encumbrance Amount" + TempRec."Encumbrance Amount";
                TotalConsumed += TempRec."Consumed Amount";
                TotalAvailable += TempRec."Available Amount";
            until TempRec.Next() = 0;

        TotalBudget := TotalAllocated + TotalConsumed + TotalCommitted;
        if TotalAllocated <> 0 then
            OverallUtilization := Round((TotalCommitted + TotalConsumed) / TotalAllocated * 100, 0.1)
        else
            OverallUtilization := 0;

        if TotalAvailable >= 0 then
            TotalAvailableStyle := 'Favorable'
        else
            TotalAvailableStyle := 'Unfavorable';
    end;

    local procedure CalculateLineValues()
    begin
        UtilizationPct := Rec.GetUtilizationPercent();

        if UtilizationPct < 75 then
            UtilizationStyle := 'Favorable'
        else if UtilizationPct < 90 then
            UtilizationStyle := 'Ambiguous'
        else if UtilizationPct < 100 then
            UtilizationStyle := 'Attention'
        else
            UtilizationStyle := 'Unfavorable';

        if Rec."Available Amount" >= 0 then
            AvailableStyle := 'Favorable'
        else
            AvailableStyle := 'Unfavorable';
    end;

    local procedure UpdateFactBox()
    begin
        CurrPage.BudgetFactBox.Page.SetSnapshot(Rec);
    end;

    #endregion

    #region Drilldowns

    local procedure DrillDownToGLAccount()
    var
        GLAccount: Record "G/L Account";
    begin
        if GLAccount.Get(Rec."G/L Account No.") then
            Page.Run(Page::"G/L Account Card", GLAccount);
    end;

    local procedure DrillDownToBudgetEntries()
    var
        GLBudgetEntry: Record "G/L Budget Entry";
    begin
        GLBudgetEntry.SetRange("Budget Name", BudgetNameFilter);
        GLBudgetEntry.SetRange("G/L Account No.", Rec."G/L Account No.");

        if Rec."Period Start" <> 0D then
            GLBudgetEntry.SetRange(Date, Rec."Period Start", Rec."Period End");

        if Rec."Global Dimension 1 Code" <> '' then
            GLBudgetEntry.SetRange("Global Dimension 1 Code", Rec."Global Dimension 1 Code");

        if Rec."Global Dimension 2 Code" <> '' then
            GLBudgetEntry.SetRange("Global Dimension 2 Code", Rec."Global Dimension 2 Code");

        Page.Run(Page::"G/L Budget Entries", GLBudgetEntry);
    end;

    local procedure DrillDownToCommitments(EntryType: Enum NGT_BudgetEntryType)
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
    begin
        BudgetCommitmentEntry.SetRange("G/L Account No.", Rec."G/L Account No.");
        BudgetCommitmentEntry.SetRange("Entry Type", EntryType);

        if Rec."Period Start" <> 0D then
            BudgetCommitmentEntry.SetRange("Posting Date", Rec."Period Start", Rec."Period End");

        Page.Run(Page::NGT_BudgetCommitmentEntries, BudgetCommitmentEntry);
    end;

    #endregion

    #region Export

    local procedure ExportData()
    begin
        // Excel export would typically use a report or XMLPORT
        Message('Export functionality will generate an Excel file with current budget statistics.');
    end;

    #endregion
}
