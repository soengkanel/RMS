/// <summary>
/// List page for Budget Journal Batches.
/// Allows management of batches under a journal template.
/// </summary>
page 64318 NGT_BudgetJnlBatches
{
    Caption = 'Budget Journal Batches';
    PageType = List;
    SourceTable = NGT_BudgetJournalBatch;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Batches)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the journal batch.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the batch.';
                }
                field("Ignore Template Restriction"; Rec."Ignore Template Restriction")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if template restrictions can be ignored for this batch.';
                }
                field("Restrict to Allowed Users"; Rec."Restrict to Allowed Users")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if only specified users can use this batch.';
                }
                field("Allowed User IDs"; Rec."Allowed User IDs")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the comma-separated list of user IDs allowed to use this batch.';
                }
                field("Override Require Approval"; Rec."Override Require Approval")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the template approval setting should be overridden.';
                }
                field("Override Approver User ID"; Rec."Override Approver User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies an approver to override the template default.';
                }
                field("Override Max Line Amount"; Rec."Override Max Line Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a max line amount to override the template default.';
                }
                field("Override Max Batch Amount"; Rec."Override Max Batch Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a max batch amount to override the template default.';
                }
                field("No. of Lines"; Rec."No. of Lines")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the number of lines in this batch.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the batch is blocked.';
                }
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenJournal)
            {
                Caption = 'Open Journal';
                ToolTip = 'Open the budget journal for this batch.';
                ApplicationArea = All;
                Image = OpenJournal;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    OpenBudgetJournal();
                end;
            }
        }
    }

    local procedure OpenBudgetJournal()
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
        BudgetTransferJnl: Page NGT_BudgetTransferJournal;
        BudgetRevisionJnl: Page NGT_BudgetRevisionJournal;
    begin
        Rec.ValidateUserAccess();

        if JnlTemplate.Get(Rec."Journal Template Name") then begin
            JnlTemplate.CheckBlocked();

            case JnlTemplate.Type of
                JnlTemplate.Type::Transfer:
                    begin
                        BudgetTransferJnl.SetTemplateName(Rec."Journal Template Name");
                        BudgetTransferJnl.SetBatchName(Rec.Name);
                        BudgetTransferJnl.Run();
                    end;
                JnlTemplate.Type::Revision:
                    begin
                        BudgetRevisionJnl.SetTemplateName(Rec."Journal Template Name");
                        BudgetRevisionJnl.SetBatchName(Rec.Name);
                        BudgetRevisionJnl.Run();
                    end;
            end;
        end;
    end;
}
