/// <summary>
/// Extends Purchase Order Subform with budget control fields.
/// Displays Budget Date, Dimension selection, and validation status.
/// </summary>
pageextension 64500 NGT_PurchOrderSubformExt extends "Purchase Order Subform"
{
    layout
    {
        addafter("Line Amount")
        {
            field("NGT Budget Check Status"; Rec."NGT Budget Check Status")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the budget validation status for this line.';
                StyleExpr = BudgetStatusStyle;
                Editable = false;
            }
            field("NGT Budget Available"; Rec."NGT Budget Available")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the available budget amount for the mapped G/L Account.';
                StyleExpr = BudgetAvailableStyle;
                Editable = false;
                BlankZero = true;
            }
            field("NGT Budget Date"; Rec."NGT Budget Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the date to use for budget validation. If blank, the posting date is used.';
                Visible = ShowBudgetDate;
            }
            field("NGT Budget Dimension 1"; Rec."NGT Budget Dimension 1")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the first budget dimension value to validate against.';
                Visible = ShowBudgetDimensions;
            }
            field("NGT Budget Dimension 2"; Rec."NGT Budget Dimension 2")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the second budget dimension value to validate against.';
                Visible = ShowBudgetDimensions;
            }
            field("NGT Budget G/L Account"; Rec."NGT Budget G/L Account")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the G/L Account mapped for budget validation based on posting setup.';
                Editable = false;
                Visible = false;
            }
            field("NGT Budget Message"; Rec."NGT Budget Message")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the budget validation message or error details.';
                Editable = false;
                Visible = false;
            }
        }
    }

    actions
    {
        addafter(DeferralSchedule)
        {
            action(NGTCheckBudget)
            {
                Caption = 'Check Budget';
                ToolTip = 'Validate this line against the budget.';
                ApplicationArea = All;
                Image = CalculateCost;

                trigger OnAction()
                begin
                    CheckLineBudget();
                end;
            }
            action(NGTShowBudgetDetails)
            {
                Caption = 'Budget Details';
                ToolTip = 'Show detailed budget information for this line.';
                ApplicationArea = All;
                Image = ViewDetails;

                trigger OnAction()
                begin
                    ShowBudgetDetails();
                end;
            }
        }
    }

    var
        BudgetStatusStyle: Text;
        BudgetAvailableStyle: Text;
        ShowBudgetDate: Boolean;
        ShowBudgetDimensions: Boolean;

    trigger OnOpenPage()
    begin
        SetVisibility();
    end;

    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SetStyles();
    end;

    local procedure SetVisibility()
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();
        ShowBudgetDate := BudgetControlSetup."Enable Budget Control";
        ShowBudgetDimensions := BudgetControlSetup."Enable Budget Control" and
                                not BudgetControlSetup."Ignore Dimension For Budget";
    end;

    local procedure SetStyles()
    begin
        // Budget Status Style
        case Rec."NGT Budget Check Status" of
            Rec."NGT Budget Check Status"::Passed:
                BudgetStatusStyle := 'Favorable';
            Rec."NGT Budget Check Status"::Failed:
                BudgetStatusStyle := 'Unfavorable';
            Rec."NGT Budget Check Status"::Warning:
                BudgetStatusStyle := 'Attention';
            Rec."NGT Budget Check Status"::Pending:
                BudgetStatusStyle := 'Standard';
            Rec."NGT Budget Check Status"::Skipped:
                BudgetStatusStyle := 'Subordinate';
        end;

        // Budget Available Style
        if Rec."NGT Budget Available" >= Rec."Line Amount" then
            BudgetAvailableStyle := 'Favorable'
        else if Rec."NGT Budget Available" >= 0 then
            BudgetAvailableStyle := 'Attention'
        else
            BudgetAvailableStyle := 'Unfavorable';
    end;

    local procedure CheckLineBudget()
    var
        PurchaseHeader: Record "Purchase Header";
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then begin
            Message('Budget control is not enabled.');
            exit;
        end;

        if not PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
            exit;

        BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, Rec, BudgetSnapshot);
        Rec.UpdateBudgetStatistics(BudgetSnapshot);

        case BudgetSnapshot."Validation Result" of
            BudgetSnapshot."Validation Result"::Passed:
                Rec."NGT Budget Check Status" := Rec."NGT Budget Check Status"::Passed;
            BudgetSnapshot."Validation Result"::Failed:
                Rec."NGT Budget Check Status" := Rec."NGT Budget Check Status"::Failed;
            BudgetSnapshot."Validation Result"::Warning:
                Rec."NGT Budget Check Status" := Rec."NGT Budget Check Status"::Warning;
            BudgetSnapshot."Validation Result"::Skipped:
                Rec."NGT Budget Check Status" := Rec."NGT Budget Check Status"::Skipped;
        end;

        Rec."NGT Budget Message" := BudgetSnapshot."Validation Message";
        Rec.Modify(false);

        CurrPage.Update(false);

        if BudgetSnapshot."Validation Message" <> '' then
            Message(BudgetSnapshot."Validation Message");
    end;

    local procedure ShowBudgetDetails()
    var
        PurchaseHeader: Record "Purchase Header";
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        BudgetFactBox: Page NGT_BudgetStatisticsFactBox;
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then begin
            Message('Budget control is not enabled.');
            exit;
        end;

        if not PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
            exit;

        BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, Rec, BudgetSnapshot);
        BudgetFactBox.SetSnapshot(BudgetSnapshot);
        BudgetFactBox.Run();
    end;
}
