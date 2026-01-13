/// <summary>
/// FactBox page displaying budget statistics snapshot with drilldown capabilities.
/// Shows allocated, committed, consumed, and available amounts.
/// </summary>
page 64304 NGT_BudgetStatisticsFactBox
{
    Caption = 'Budget Statistics';
    PageType = CardPart;
    SourceTable = NGT_BudgetSnapshot;
    SourceTableTemporary = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(BudgetStatus)
            {
                Caption = 'Budget Status';
                ShowCaption = false;

                field("G/L Account No."; Rec."G/L Account No.")
                {
                    ApplicationArea = All;
                    Caption = 'G/L Account';
                    ToolTip = 'Specifies the G/L account for budget statistics.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToGLAccount();
                    end;
                }
                field(PeriodText; PeriodText)
                {
                    ApplicationArea = All;
                    Caption = 'Period';
                    ToolTip = 'Specifies the budget period.';
                    Editable = false;
                }
            }
            group(Amounts)
            {
                Caption = 'Amounts';

                field("Allocated Amount"; Rec."Allocated Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Allocated';
                    ToolTip = 'Specifies the total allocated budget amount.';
                    DrillDown = true;
                    Style = Strong;
                    StyleExpr = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToGLBudgetEntries();
                    end;
                }
                field("Carry Forward Amount"; Rec."Carry Forward Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Carry Forward';
                    ToolTip = 'Specifies the amount carried forward from previous periods.';
                    Visible = ShowCarryForward;
                }
                field("Adjustment Amount"; Rec."Adjustment Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Adjustments';
                    ToolTip = 'Specifies the total adjustment amount.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Adjustment);
                    end;
                }
            }
            group(Commitments)
            {
                Caption = 'Commitments';

                field("Pre-Encumbrance Amount"; Rec."Pre-Encumbrance Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Pre-Encumbrance';
                    ToolTip = 'Specifies the pre-encumbered amount (requisitions).';
                    DrillDown = true;
                    Visible = ShowPreEncumbrance;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::PreEncumbrance);
                    end;
                }
                field("Encumbrance Amount"; Rec."Encumbrance Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Encumbrance';
                    ToolTip = 'Specifies the encumbered amount (purchase orders).';
                    DrillDown = true;
                    Visible = ShowEncumbrance;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Encumbrance);
                    end;
                }
                field("Consumed Amount"; Rec."Consumed Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Consumed';
                    ToolTip = 'Specifies the consumed amount (posted invoices).';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Consumption);
                    end;
                }
            }
            group(Available)
            {
                Caption = 'Available';

                field("Available Amount"; Rec."Available Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Available Budget';
                    ToolTip = 'Specifies the remaining available budget.';
                    Style = Favorable;
                    StyleExpr = AvailableIsPositive;
                }
                field(UtilizationPercent; UtilizationPercent)
                {
                    ApplicationArea = All;
                    Caption = 'Utilization %';
                    ToolTip = 'Specifies the budget utilization percentage.';
                    DecimalPlaces = 1 : 1;
                    StyleExpr = UtilizationStyle;
                }
            }
            group(Validation)
            {
                Caption = 'Validation';
                Visible = ShowValidation;

                field("Requested Amount"; Rec."Requested Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Requested';
                    ToolTip = 'Specifies the requested amount being validated.';
                }
                field("Validation Result"; Rec."Validation Result")
                {
                    ApplicationArea = All;
                    Caption = 'Result';
                    ToolTip = 'Specifies the validation result.';
                    StyleExpr = ValidationResultStyle;
                }
            }
        }
    }

    var
        PeriodText: Text;
        UtilizationPercent: Decimal;
        UtilizationStyle: Text;
        ValidationResultStyle: Text;
        AvailableIsPositive: Boolean;
        ShowCarryForward: Boolean;
        ShowPreEncumbrance: Boolean;
        ShowEncumbrance: Boolean;
        ShowValidation: Boolean;

    trigger OnAfterGetRecord()
    begin
        UpdateDisplayValues();
    end;

    #region Public Methods

    /// <summary>
    /// Sets the snapshot data to display in the FactBox.
    /// </summary>
    /// <param name="BudgetSnapshot">The snapshot record to display.</param>
    procedure SetSnapshot(BudgetSnapshot: Record NGT_BudgetSnapshot)
    begin
        Rec.DeleteAll();

        if BudgetSnapshot."G/L Account No." = '' then
            exit;

        Rec := BudgetSnapshot;
        Rec."Entry No." := 1;
        Rec.Insert();

        CurrPage.Update(false);
    end;

    /// <summary>
    /// Clears the FactBox display.
    /// </summary>
    procedure ClearSnapshot()
    begin
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;

    /// <summary>
    /// Sets visibility options for the FactBox.
    /// </summary>
    /// <param name="ShowPreEnc">Show pre-encumbrance field.</param>
    /// <param name="ShowEnc">Show encumbrance field.</param>
    /// <param name="ShowCarryFwd">Show carry forward field.</param>
    /// <param name="ShowValid">Show validation section.</param>
    procedure SetVisibility(ShowPreEnc: Boolean; ShowEnc: Boolean; ShowCarryFwd: Boolean; ShowValid: Boolean)
    begin
        ShowPreEncumbrance := ShowPreEnc;
        ShowEncumbrance := ShowEnc;
        ShowCarryForward := ShowCarryFwd;
        ShowValidation := ShowValid;
        CurrPage.Update(false);
    end;

    #endregion

    #region Display Helpers

    local procedure UpdateDisplayValues()
    begin
        // Period text
        if (Rec."Period Start" <> 0D) and (Rec."Period End" <> 0D) then
            PeriodText := StrSubstNo('%1 - %2', Rec."Period Start", Rec."Period End")
        else
            PeriodText := '';

        // Utilization
        UtilizationPercent := Rec.GetUtilizationPercent();
        SetUtilizationStyle();

        // Available style
        AvailableIsPositive := Rec."Available Amount" >= 0;

        // Validation result style
        SetValidationResultStyle();
    end;

    local procedure SetUtilizationStyle()
    begin
        if UtilizationPercent < 75 then
            UtilizationStyle := 'Favorable'
        else if UtilizationPercent < 90 then
            UtilizationStyle := 'Ambiguous'
        else if UtilizationPercent < 100 then
            UtilizationStyle := 'Attention'
        else
            UtilizationStyle := 'Unfavorable';
    end;

    local procedure SetValidationResultStyle()
    begin
        case Rec."Validation Result" of
            Rec."Validation Result"::Passed:
                ValidationResultStyle := 'Favorable';
            Rec."Validation Result"::Failed:
                ValidationResultStyle := 'Unfavorable';
            Rec."Validation Result"::Warning:
                ValidationResultStyle := 'Attention';
            Rec."Validation Result"::Skipped:
                ValidationResultStyle := 'Subordinate';
        end;
    end;

    #endregion

    #region Drilldowns

    local procedure DrillDownToGLAccount()
    var
        GLAccount: Record "G/L Account";
    begin
        if Rec."G/L Account No." = '' then
            exit;

        if GLAccount.Get(Rec."G/L Account No.") then
            Page.Run(Page::"G/L Account Card", GLAccount);
    end;

    local procedure DrillDownToGLBudgetEntries()
    var
        GLBudgetEntry: Record "G/L Budget Entry";
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        if Rec."G/L Account No." = '' then
            exit;

        BudgetControlSetup.GetSetup();

        GLBudgetEntry.SetRange("Budget Name", Rec."Budget Name");
        GLBudgetEntry.SetRange("G/L Account No.", Rec."G/L Account No.");

        if Rec."Period Start" <> 0D then
            GLBudgetEntry.SetRange(Date, Rec."Period Start", Rec."Period End");

        if Rec."Global Dimension 1 Code" <> '' then
            GLBudgetEntry.SetRange("Global Dimension 1 Code", Rec."Global Dimension 1 Code");

        if Rec."Global Dimension 2 Code" <> '' then
            GLBudgetEntry.SetRange("Global Dimension 2 Code", Rec."Global Dimension 2 Code");

        Page.Run(Page::"G/L Budget Entries", GLBudgetEntry);
    end;

    local procedure DrillDownToCommitments(FilterEntryType: Enum NGT_BudgetEntryType)
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
    begin
        if Rec."G/L Account No." = '' then
            exit;

        BudgetCommitmentEntry.SetRange("G/L Account No.", Rec."G/L Account No.");
        BudgetCommitmentEntry.SetRange("Entry Type", FilterEntryType);

        if Rec."Period Start" <> 0D then
            BudgetCommitmentEntry.SetRange("Posting Date", Rec."Period Start", Rec."Period End");

        if Rec."Global Dimension 1 Code" <> '' then
            BudgetCommitmentEntry.SetRange("Global Dimension 1 Code", Rec."Global Dimension 1 Code");

        if Rec."Global Dimension 2 Code" <> '' then
            BudgetCommitmentEntry.SetRange("Global Dimension 2 Code", Rec."Global Dimension 2 Code");

        Page.Run(Page::NGT_BudgetCommitmentEntries, BudgetCommitmentEntry);
    end;

    #endregion
}
