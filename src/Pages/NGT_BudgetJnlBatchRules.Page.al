/// <summary>
/// List page for managing budget journal batch rules.
/// </summary>
page 64302 NGT_BudgetJnlBatchRules
{
    Caption = 'Budget Journal Batch Rules';
    PageType = List;
    SourceTable = NGT_BudgetJournalBatchRule;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Rules)
            {
                field("Journal Type"; Rec."Journal Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the journal type (Transfer or Revision).';
                }
                field("Batch Name"; Rec."Batch Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the batch name.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the batch.';
                }
                field("Restrict to Allowed Users"; Rec."Restrict to Allowed Users")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether to restrict access to allowed users only.';
                }
                field("Allowed User IDs"; Rec."Allowed User IDs")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies comma-separated list of allowed user IDs.';
                }
                field("Max Line Amount"; Rec."Max Line Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum amount per line (0 = unlimited).';
                }
                field("Max Batch Amount"; Rec."Max Batch Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum total batch amount (0 = unlimited).';
                }
                field("Require Approval"; Rec."Require Approval")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether approval is required before posting.';
                }
                field("Approver User ID"; Rec."Approver User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default approver user ID.';
                }
                field("Default Reason Code"; Rec."Default Reason Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default reason code for new lines.';
                }
                field("Reason Code Mandatory"; Rec."Reason Code Mandatory")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether reason code is mandatory.';
                }
                field("Allow Negative Revision"; Rec."Allow Negative Revision")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether negative revisions are allowed (Revision journals only).';
                }
                field("Allow Cross-Dimension Transfer"; Rec."Allow Cross-Dimension Transfer")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether cross-dimension transfers are allowed (Transfer journals only).';
                }
                field("Restrict Transfer Type"; Rec."Restrict Transfer Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies transfer restrictions: None, Different G/L Accounts Only, or Same G/L Different Dimensions.';
                }
                field("Ignore Template Restriction"; Rec."Ignore Template Restriction")
                {
                    ApplicationArea = All;
                    ToolTip = 'When enabled, bypasses the template restriction rules for this batch.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this batch is blocked.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateDefaultBatches)
            {
                Caption = 'Create Default Batches';
                ToolTip = 'Create default transfer and revision batches.';
                ApplicationArea = All;
                Image = CreateDocument;

                trigger OnAction()
                begin
                    CreateDefaultBatchRules();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    local procedure CreateDefaultBatchRules()
    var
        BatchRule: Record NGT_BudgetJournalBatchRule;
    begin
        // Create default transfer batch
        BatchRule.GetOrCreateBatchRule(BatchRule."Journal Type"::Transfer, 'DEFAULT');
        BatchRule.Description := 'Default Transfer Batch';
        BatchRule.Modify();

        // Create default revision batch
        BatchRule.GetOrCreateBatchRule(BatchRule."Journal Type"::Revision, 'DEFAULT');
        BatchRule.Description := 'Default Revision Batch';
        BatchRule."Allow Negative Revision" := true;
        BatchRule.Modify();

        Message('Default batches created.');
    end;
}
