/// <summary>
/// Extends Purchase Order page with Budget Statistics FactBox.
/// Adds budget validation actions and displays real-time budget information.
/// </summary>
pageextension 64501 NGT_PurchOrderExt extends "Purchase Order"
{
    layout
    {
        addfirst(factboxes)
        {
            part(NGTBudgetStatistics; NGT_PurchBudgetFactBox)
            {
                ApplicationArea = All;
                Caption = 'Budget Statistics';
                SubPageLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                Provider = PurchLines;
            }
        }
    }

    actions
    {
        addafter(Release)
        {
            action(NGTCheckAllBudgets)
            {
                Caption = 'Check All Budgets';
                ToolTip = 'Validate all lines against the budget before release.';
                ApplicationArea = All;
                Image = CalculateCost;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    CheckAllLineBudgets();
                end;
            }
        }
        addlast(Navigation)
        {
            action(NGTBudgetDashboard)
            {
                Caption = 'Budget Dashboard';
                ToolTip = 'Open the budget statistics dashboard.';
                ApplicationArea = All;
                Image = Statistics;
                RunObject = page NGT_BudgetStatisticsDashboard;
            }
            action(NGTCommitmentEntries)
            {
                Caption = 'Commitment Entries';
                ToolTip = 'View budget commitment entries for this document.';
                ApplicationArea = All;
                Image = EntriesList;

                trigger OnAction()
                begin
                    ShowCommitmentEntries();
                end;
            }
        }
    }

    local procedure CheckAllLineBudgets()
    var
        PurchaseLine: Record "Purchase Line";
        PurchaseHeader: Record "Purchase Header";
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        BudgetSnapshot: Record NGT_BudgetSnapshot temporary;
        PassedCount: Integer;
        FailedCount: Integer;
        WarningCount: Integer;
        SkippedCount: Integer;
        ResultMsg: Label 'Budget check completed.\Passed: %1\Failed: %2\Warnings: %3\Skipped: %4', Comment = '%1=Passed, %2=Failed, %3=Warnings, %4=Skipped';
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then begin
            Message('Budget control is not enabled.');
            exit;
        end;

        PurchaseHeader := Rec;

        PurchaseLine.SetRange("Document Type", Rec."Document Type");
        PurchaseLine.SetRange("Document No.", Rec."No.");
        PurchaseLine.SetFilter(Type, '<>%1', PurchaseLine.Type::" ");
        PurchaseLine.SetFilter("Line Amount", '>0');

        if PurchaseLine.FindSet() then
            repeat
                BudgetControlUtility.ValidatePurchaseLine(PurchaseHeader, PurchaseLine, BudgetSnapshot);
                PurchaseLine.UpdateBudgetStatistics(BudgetSnapshot);

                case BudgetSnapshot."Validation Result" of
                    BudgetSnapshot."Validation Result"::Passed:
                        begin
                            PurchaseLine."NGT Budget Check Status" := PurchaseLine."NGT Budget Check Status"::Passed;
                            PassedCount += 1;
                        end;
                    BudgetSnapshot."Validation Result"::Failed:
                        begin
                            PurchaseLine."NGT Budget Check Status" := PurchaseLine."NGT Budget Check Status"::Failed;
                            FailedCount += 1;
                        end;
                    BudgetSnapshot."Validation Result"::Warning:
                        begin
                            PurchaseLine."NGT Budget Check Status" := PurchaseLine."NGT Budget Check Status"::Warning;
                            WarningCount += 1;
                        end;
                    BudgetSnapshot."Validation Result"::Skipped:
                        begin
                            PurchaseLine."NGT Budget Check Status" := PurchaseLine."NGT Budget Check Status"::Skipped;
                            SkippedCount += 1;
                        end;
                end;

                PurchaseLine."NGT Budget Message" := BudgetSnapshot."Validation Message";
                PurchaseLine.Modify(false);
            until PurchaseLine.Next() = 0;

        CurrPage.Update(false);

        Message(ResultMsg, PassedCount, FailedCount, WarningCount, SkippedCount);
    end;

    local procedure ShowCommitmentEntries()
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        SourceType: Option " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
    begin
        SourceType := SourceType::"Purchase Order";

        BudgetCommitmentEntry.SetRange("Source Type", SourceType);
        BudgetCommitmentEntry.SetRange("Source No.", Rec."No.");

        Page.Run(Page::NGT_BudgetCommitmentEntries, BudgetCommitmentEntry);
    end;
}
