/// <summary>
/// Extends G/L Budget Entries page to show Reason Code field
/// and restrict direct modifications when budget control is enabled.
/// </summary>
pageextension 64509 NGT_GLBudgetEntriesExt extends "G/L Budget Entries"
{
    layout
    {
        addafter(Amount)
        {
            field("NGT Budget Reason Code"; Rec."NGT Budget Reason Code")
            {
                ApplicationArea = All;
                Caption = 'Reason Code';
                ToolTip = 'Identifies if this entry originated from Initial Import, Transfer, or Revision.';
                Editable = not BudgetControlEnabled;
            }
            field("NGT Source Document No."; Rec."NGT Source Document No.")
            {
                ApplicationArea = All;
                Caption = 'Source Document No.';
                ToolTip = 'Shows the document number of the transfer or revision journal that created this entry.';
                Editable = false;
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
                RunObject = page NGT_BudgetTransferJournal;
            }
            action(NGTBudgetRevision)
            {
                Caption = 'Budget Revision Journal';
                ToolTip = 'Open the budget revision journal to adjust budget amounts.';
                ApplicationArea = All;
                Image = AdjustEntries;
                RunObject = page NGT_BudgetRevisionJournal;
            }
        }
    }

    var
        BudgetControlEnabled: Boolean;

    trigger OnOpenPage()
    begin
        CheckBudgetControlStatus();
    end;

    local procedure CheckBudgetControlStatus()
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        BudgetControlSetup.GetSetup();
        BudgetControlEnabled := BudgetControlSetup."Enable Budget Control";
    end;
}
