/// <summary>
/// Subform page for Purchase Requisition lines.
/// </summary>
page 64311 NGT_PurchRequisitionSubform
{
    Caption = 'Lines';
    PageType = ListPart;
    SourceTable = NGT_PurchRequisitionLine;
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Type; Rec.Type)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line type.';
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item or G/L account number.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the line.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit of measure.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quantity.';
                }
                field("Unit Cost"; Rec."Unit Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit cost.';
                }
                field("Line Amount"; Rec."Line Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line amount.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the first shortcut dimension.';
                }
                field("Shortcut Dimension 2 Code"; Rec."Shortcut Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the second shortcut dimension.';
                }
                field("Budget Date"; Rec."Budget Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date for budget validation.';
                }
                field("Budget Check Status"; Rec."Budget Check Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the budget validation status.';
                    StyleExpr = BudgetStatusStyle;
                }
                field("Budget Available"; Rec."Budget Available")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the available budget amount.';
                    StyleExpr = BudgetAvailableStyle;
                }
                field("NGT Budget G/L Account"; Rec."NGT Budget G/L Account")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the G/L Account for budget validation.';
                    Visible = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CheckBudget)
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
        }
    }

    var
        BudgetStatusStyle: Text;
        BudgetAvailableStyle: Text;

    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SetStyles();
    end;

    local procedure SetStyles()
    begin
        case Rec."Budget Check Status" of
            Rec."Budget Check Status"::Passed:
                BudgetStatusStyle := 'Favorable';
            Rec."Budget Check Status"::Failed:
                BudgetStatusStyle := 'Unfavorable';
            Rec."Budget Check Status"::Warning:
                BudgetStatusStyle := 'Attention';
            Rec."Budget Check Status"::Pending:
                BudgetStatusStyle := 'Standard';
            Rec."Budget Check Status"::Skipped:
                BudgetStatusStyle := 'Subordinate';
        end;

        if Rec."Budget Available" >= Rec."Line Amount" then
            BudgetAvailableStyle := 'Favorable'
        else if Rec."Budget Available" >= 0 then
            BudgetAvailableStyle := 'Attention'
        else
            BudgetAvailableStyle := 'Unfavorable';
    end;

    local procedure CheckLineBudget()
    var
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        GLAccountNo: Code[20];
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then begin
            Message('Budget control is not enabled.');
            exit;
        end;

        GLAccountNo := Rec.GetBudgetGLAccount();
        if GLAccountNo = '' then begin
            Rec."Budget Check Status" := Rec."Budget Check Status"::Skipped;
            Rec."Budget Check Message" := 'No G/L Account mapped for budget check.';
            Rec.Modify(false);
            CurrPage.Update(false);
            exit;
        end;

        BudgetControlSetup.GetSetup();

        BudgetSnapshotHelper.BuildSnapshot(
            BudgetControlSetup."G/L Budget Name",
            GLAccountNo,
            Rec."Budget Date",
            0, // No dimension set ID for requisition lines
            Rec."Line Amount",
            BudgetSnapshot);

        Rec."Budget Available" := BudgetSnapshot."Available Amount";

        case BudgetSnapshot."Validation Result" of
            BudgetSnapshot."Validation Result"::Passed:
                begin
                    Rec."Budget Check Status" := Rec."Budget Check Status"::Passed;
                    Rec."Budget Check Message" := 'Budget available.';
                end;
            BudgetSnapshot."Validation Result"::Failed:
                begin
                    Rec."Budget Check Status" := Rec."Budget Check Status"::Failed;
                    Rec."Budget Check Message" := BudgetSnapshot."Validation Message";
                end;
            BudgetSnapshot."Validation Result"::Warning:
                begin
                    Rec."Budget Check Status" := Rec."Budget Check Status"::Warning;
                    Rec."Budget Check Message" := BudgetSnapshot."Validation Message";
                end;
            BudgetSnapshot."Validation Result"::Skipped:
                begin
                    Rec."Budget Check Status" := Rec."Budget Check Status"::Skipped;
                    Rec."Budget Check Message" := 'No budget defined.';
                end;
        end;

        Rec.Modify(false);
        CurrPage.Update(false);

        if Rec."Budget Check Message" <> '' then
            Message(Rec."Budget Check Message");
    end;
}
