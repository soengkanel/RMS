/// <summary>
/// FactBox page displaying budget statistics for Purchase Order lines.
/// Shows real-time budget allocation, commitments, and availability.
/// </summary>
page 64309 NGT_PurchBudgetFactBox
{
    Caption = 'Budget Statistics';
    PageType = CardPart;
    SourceTable = "Purchase Line";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(BudgetInfo)
            {
                Caption = 'Budget Information';
                ShowCaption = false;

                field(MappedGLAccount; MappedGLAccount)
                {
                    ApplicationArea = All;
                    Caption = 'Mapped G/L Account';
                    ToolTip = 'Shows the G/L Account used for budget validation based on posting setup.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    var
                        GLAccount: Record "G/L Account";
                    begin
                        if GLAccount.Get(MappedGLAccount) then
                            Page.Run(Page::"G/L Account Card", GLAccount);
                    end;
                }
                field(BudgetCheckPeriod; BudgetCheckPeriod)
                {
                    ApplicationArea = All;
                    Caption = 'Budget Check Period';
                    ToolTip = 'Shows the period (Monthly, Quarterly, or Yearly) being validated.';
                }
            }
            group(Amounts)
            {
                Caption = 'Budget Amounts';

                field(Allocated; Allocated)
                {
                    ApplicationArea = All;
                    Caption = 'Allocated';
                    ToolTip = 'The total budget amount assigned to the G/L account and dimension combination for the period.';
                    Style = Strong;
                    StyleExpr = true;
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToBudgetEntries();
                    end;
                }
                field(PreEncumbrance; PreEncumbrance)
                {
                    ApplicationArea = All;
                    Caption = 'Pre-encumbrance';
                    ToolTip = 'Funds reserved from early-stage documents like purchase requisitions.';
                    Visible = ShowPreEncumbrance;
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::PreEncumbrance);
                    end;
                }
                field(Encumbrance; Encumbrance)
                {
                    ApplicationArea = All;
                    Caption = 'Encumbrance';
                    ToolTip = 'Funds reserved from released purchase orders not yet invoiced.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Encumbrance);
                    end;
                }
                field(Invoiced; Invoiced)
                {
                    ApplicationArea = All;
                    Caption = 'Amount Used Invoice';
                    ToolTip = 'Funds recorded after purchases have been posted to payable/inventory accounts.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Consumption);
                    end;
                }
                field(Consumed; Consumed)
                {
                    ApplicationArea = All;
                    Caption = 'Consumed';
                    ToolTip = 'The total amount that has been fully expensed.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        DrillDownToCommitments("NGT_BudgetEntryType"::Consumption);
                    end;
                }
            }
            group(Available)
            {
                Caption = 'Availability';

                field(BudgetAvailable; BudgetAvailable)
                {
                    ApplicationArea = All;
                    Caption = 'Budget Available Amount';
                    ToolTip = 'The remaining budget after deducting encumbrances and consumed amounts from the allocated budget.';
                    StyleExpr = AvailableStyle;
                    Style = Strong;
                }
                field(LineAmount; Rec."Line Amount")
                {
                    ApplicationArea = All;
                    Caption = 'Current Line Amount';
                    ToolTip = 'The amount of the current purchase line.';
                }
                field(RemainingAfterLine; RemainingAfterLine)
                {
                    ApplicationArea = All;
                    Caption = 'Remaining After This Line';
                    ToolTip = 'The budget that would remain after posting this line.';
                    StyleExpr = RemainingStyle;
                }
            }
            group(Status)
            {
                Caption = 'Validation Status';

                field(BudgetStatus; Rec."NGT Budget Check Status")
                {
                    ApplicationArea = All;
                    Caption = 'Status';
                    ToolTip = 'Shows the budget validation status for this line.';
                    StyleExpr = StatusStyle;
                }
                field(BudgetMessage; Rec."NGT Budget Message")
                {
                    ApplicationArea = All;
                    Caption = 'Message';
                    ToolTip = 'Shows the budget validation message.';
                    MultiLine = true;
                }
            }
        }
    }

    var
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        MappedGLAccount: Code[20];
        BudgetCheckPeriod: Text[50];
        Allocated: Decimal;
        PreEncumbrance: Decimal;
        Encumbrance: Decimal;
        Invoiced: Decimal;
        Consumed: Decimal;
        BudgetAvailable: Decimal;
        RemainingAfterLine: Decimal;
        AvailableStyle: Text;
        RemainingStyle: Text;
        StatusStyle: Text;
        ShowPreEncumbrance: Boolean;
        SnapshotLoaded: Boolean;

    trigger OnAfterGetRecord()
    begin
        LoadBudgetData();
        SetStyles();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LoadBudgetData();
        SetStyles();
    end;

    local procedure LoadBudgetData()
    var
        PurchaseHeader: Record "Purchase Header";
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetAccountMapper: Codeunit NGT_BudgetAccountMapper;
    begin
        ClearValues();

        if Rec."Line No." = 0 then
            exit;

        if Rec.Type = Rec.Type::" " then
            exit;

        if not BudgetControlUtility.IsBudgetControlEnabled() then
            exit;

        if not PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
            exit;

        BudgetControlSetup.GetSetup();
        ShowPreEncumbrance := true;

        // Resolve G/L Account
        if not BudgetAccountMapper.ResolveBudgetGLAccount(Rec, MappedGLAccount) then begin
            MappedGLAccount := '';
            exit;
        end;

        // Get budget snapshot
        BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, Rec, BudgetSnapshot);
        SnapshotLoaded := true;

        // Populate display values
        MappedGLAccount := BudgetSnapshot."G/L Account No.";
        Allocated := BudgetSnapshot."Allocated Amount" + BudgetSnapshot."Carry Forward Amount";
        PreEncumbrance := BudgetSnapshot."Pre-Encumbrance Amount";
        Encumbrance := BudgetSnapshot."Encumbrance Amount";
        Consumed := BudgetSnapshot."Consumed Amount";
        Invoiced := Consumed; // In this context, Invoiced = Consumed
        BudgetAvailable := BudgetSnapshot."Available Amount";
        RemainingAfterLine := BudgetAvailable - Rec."Line Amount";

        if (BudgetSnapshot."Period Start" <> 0D) and (BudgetSnapshot."Period End" <> 0D) then
            BudgetCheckPeriod := StrSubstNo('%1 - %2', BudgetSnapshot."Period Start", BudgetSnapshot."Period End")
        else
            BudgetCheckPeriod := Format(BudgetControlSetup."Budget Control Interval");
    end;

    local procedure ClearValues()
    begin
        Clear(BudgetSnapshot);
        MappedGLAccount := '';
        BudgetCheckPeriod := '';
        Allocated := 0;
        PreEncumbrance := 0;
        Encumbrance := 0;
        Invoiced := 0;
        Consumed := 0;
        BudgetAvailable := 0;
        RemainingAfterLine := 0;
        SnapshotLoaded := false;
    end;

    local procedure SetStyles()
    begin
        // Available Style
        if BudgetAvailable >= Rec."Line Amount" then
            AvailableStyle := 'Favorable'
        else if BudgetAvailable >= 0 then
            AvailableStyle := 'Attention'
        else
            AvailableStyle := 'Unfavorable';

        // Remaining Style
        if RemainingAfterLine >= 0 then
            RemainingStyle := 'Favorable'
        else
            RemainingStyle := 'Unfavorable';

        // Status Style
        case Rec."NGT Budget Check Status" of
            Rec."NGT Budget Check Status"::Passed:
                StatusStyle := 'Favorable';
            Rec."NGT Budget Check Status"::Failed:
                StatusStyle := 'Unfavorable';
            Rec."NGT Budget Check Status"::Warning:
                StatusStyle := 'Attention';
            Rec."NGT Budget Check Status"::Pending:
                StatusStyle := 'Standard';
            Rec."NGT Budget Check Status"::Skipped:
                StatusStyle := 'Subordinate';
        end;
    end;

    local procedure DrillDownToBudgetEntries()
    var
        GLBudgetEntry: Record "G/L Budget Entry";
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        if not SnapshotLoaded then
            exit;

        BudgetControlSetup.GetSetup();

        GLBudgetEntry.SetRange("Budget Name", BudgetControlSetup."G/L Budget Name");
        GLBudgetEntry.SetRange("G/L Account No.", MappedGLAccount);

        if BudgetSnapshot."Period Start" <> 0D then
            GLBudgetEntry.SetRange(Date, BudgetSnapshot."Period Start", BudgetSnapshot."Period End");

        Page.Run(Page::"G/L Budget Entries", GLBudgetEntry);
    end;

    local procedure DrillDownToCommitments(EntryType: Enum NGT_BudgetEntryType)
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
    begin
        if not SnapshotLoaded then
            exit;

        BudgetCommitmentEntry.SetRange("G/L Account No.", MappedGLAccount);
        BudgetCommitmentEntry.SetRange("Entry Type", EntryType);

        if BudgetSnapshot."Period Start" <> 0D then
            BudgetCommitmentEntry.SetRange("Posting Date", BudgetSnapshot."Period Start", BudgetSnapshot."Period End");

        Page.Run(Page::NGT_BudgetCommitmentEntries, BudgetCommitmentEntry);
    end;
}
