/// <summary>
/// Card page for Budget Journal Template configuration.
/// </summary>
page 64317 NGT_BudgetJnlTemplateCard
{
    Caption = 'Budget Journal Template';
    PageType = Card;
    SourceTable = NGT_BudgetJournalTemplate;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the journal template.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the journal template.';
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of budget journal (Transfer or Revision).';
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the template is blocked.';
                }
            }
            group(Restrictions)
            {
                Caption = 'Restrictions';

                field("Transfer Restriction"; Rec."Transfer Restriction")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies what type of transfers are allowed in this template.';
                    Enabled = Rec.Type = Rec.Type::Transfer;
                }
                field("Allow Negative Revision"; Rec."Allow Negative Revision")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if negative revisions (budget decreases) are allowed.';
                    Enabled = Rec.Type = Rec.Type::Revision;
                }
            }
            group(ReasonCodes)
            {
                Caption = 'Reason Codes';

                field("Reason Code Mandatory"; Rec."Reason Code Mandatory")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if a reason code is required on all journal lines.';
                }
                field("Default Reason Code"; Rec."Default Reason Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default reason code for new journal lines.';
                }
            }
            group(Approval)
            {
                Caption = 'Approval';

                field("Require Approval"; Rec."Require Approval")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if approval is required before posting.';
                }
                field("Default Approver User ID"; Rec."Default Approver User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default approver for this template.';
                }
                field("Approval Workflow Code"; Rec."Approval Workflow Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the approval workflow to use for this template.';
                }
            }
            group(Limits)
            {
                Caption = 'Amount Limits';

                field("Max Line Amount"; Rec."Max Line Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum amount allowed per journal line.';
                }
                field("Max Batch Amount"; Rec."Max Batch Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum total amount allowed per batch.';
                }
            }
            group(Statistics)
            {
                Caption = 'Statistics';

                field("No. of Batches"; Rec."No. of Batches")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the number of batches under this template.';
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
        area(Navigation)
        {
            action(Batches)
            {
                Caption = 'Batches';
                ToolTip = 'View or edit batches for this template.';
                ApplicationArea = All;
                Image = Journal;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = page NGT_BudgetJnlBatches;
                RunPageLink = "Journal Template Name" = field(Name);
            }
        }
        area(Processing)
        {
            action(OpenJournal)
            {
                Caption = 'Open Journal';
                ToolTip = 'Open the budget journal for this template.';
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
        BudgetTransferJnl: Page NGT_BudgetTransferJournal;
        BudgetRevisionJnl: Page NGT_BudgetRevisionJournal;
    begin
        Rec.CheckBlocked();

        case Rec.Type of
            Rec.Type::Transfer:
                begin
                    BudgetTransferJnl.SetTemplateName(Rec.Name);
                    BudgetTransferJnl.Run();
                end;
            Rec.Type::Revision:
                begin
                    BudgetRevisionJnl.SetTemplateName(Rec.Name);
                    BudgetRevisionJnl.Run();
                end;
        end;
    end;
}
