/// <summary>
/// List page for Budget Journal Templates.
/// Allows configuration of template types, restrictions, and workflow settings.
/// </summary>
page 64316 NGT_BudgetJnlTemplates
{
    Caption = 'Budget Journal Templates';
    PageType = List;
    SourceTable = NGT_BudgetJournalTemplate;
    ApplicationArea = All;
    UsageCategory = Administration;
    CardPageId = NGT_BudgetJnlTemplateCard;

    layout
    {
        area(Content)
        {
            repeater(Templates)
            {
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
                field("Transfer Restriction"; Rec."Transfer Restriction")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies what type of transfers are allowed in this template.';
                }
                field("Require Approval"; Rec."Require Approval")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if approval is required before posting.';
                }
                field("No. of Batches"; Rec."No. of Batches")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the number of batches under this template.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if the template is blocked.';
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
