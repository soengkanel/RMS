/// <summary>
/// Extends G/L Budget Names page to provide navigation to budget journals.
/// When budget control is enabled, users should use Transfer/Revision journals.
/// </summary>
pageextension 64508 NGT_GLBudgetExt extends "G/L Budget Names"
{
    layout
    {
        addafter(Blocked)
        {
            field(NGTBudgetControlEnabled; IsBudgetControlled)
            {
                ApplicationArea = All;
                Caption = 'Budget Control Active';
                ToolTip = 'Indicates if budget control is enabled for this budget. When active, use Transfer/Revision journals for changes.';
                Editable = false;
                StyleExpr = 'Attention';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(NGTBudgetTransfer)
            {
                Caption = 'Budget Transfer Journal';
                ToolTip = 'Open the budget transfer journal to move funds between accounts.';
                ApplicationArea = All;
                Image = TransferOrder;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = page NGT_BudgetTransferJournal;
            }
            action(NGTBudgetRevision)
            {
                Caption = 'Budget Revision Journal';
                ToolTip = 'Open the budget revision journal to adjust budget amounts.';
                ApplicationArea = All;
                Image = AdjustEntries;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = page NGT_BudgetRevisionJournal;
            }
        }
        addlast(Navigation)
        {
            action(NGTBudgetControlSetup)
            {
                Caption = 'Budget Control Setup';
                ToolTip = 'Open the budget control setup.';
                ApplicationArea = All;
                Image = Setup;
                RunObject = page NGT_BudgetControlSetup;
            }
        }
    }

    var
        IsBudgetControlled: Boolean;

    trigger OnAfterGetRecord()
    begin
        CheckBudgetControlStatus();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CheckBudgetControlStatus();
    end;

    local procedure CheckBudgetControlStatus()
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();
        IsBudgetControlled := BudgetControlSetup."Enable Budget Control" and
                              (BudgetControlSetup."G/L Budget Name" = Rec.Name);
    end;
}
