/// <summary>
/// Card page for Purchase Requisition document.
/// Used for pre-encumbrance tracking before Purchase Orders.
/// </summary>
page 64310 NGT_PurchaseRequisition
{
    Caption = 'Purchase Requisition';
    PageType = Document;
    SourceTable = NGT_PurchaseRequisition;
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the requisition number.';

                    trigger OnAssistEdit()
                    begin
                        if Rec.AssistEdit(xRec) then
                            CurrPage.Update();
                    end;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the requisition.';
                }
                field("Requester ID"; Rec."Requester ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user who created the requisition.';
                }
                field("Request Date"; Rec."Request Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date of the requisition request.';
                }
                field("Required Date"; Rec."Required Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the items/services are required.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the requisition.';
                    StyleExpr = StatusStyle;
                }
            }
            group(Vendor)
            {
                Caption = 'Vendor';

                field("Vendor No."; Rec."Vendor No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the suggested vendor.';
                }
                field("Vendor Name"; Rec."Vendor Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vendor name.';
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the location for delivery.';
                }
            }
            part(Lines; NGT_PurchRequisitionSubform)
            {
                ApplicationArea = All;
                SubPageLink = "Document No." = field("No.");
                UpdatePropagation = Both;
            }
            group(Budget)
            {
                Caption = 'Budget';

                field("Budget Check Status"; Rec."Budget Check Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the overall budget check status.';
                    StyleExpr = BudgetStatusStyle;
                }
                field("Budget Check Message"; Rec."Budget Check Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the budget validation message.';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total amount of the requisition.';
                }
            }
            group(Conversion)
            {
                Caption = 'Conversion';
                Visible = Rec.Status = Rec.Status::Converted;

                field("Purchase Order No."; Rec."Purchase Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the created purchase order number.';

                    trigger OnDrillDown()
                    var
                        PurchaseHeader: Record "Purchase Header";
                    begin
                        if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, Rec."Purchase Order No.") then
                            Page.Run(Page::"Purchase Order", PurchaseHeader);
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(BudgetFactBox; NGT_BudgetStatisticsFactBox)
            {
                ApplicationArea = All;
                Caption = 'Budget Statistics';
            }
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
            action(Release)
            {
                Caption = 'Release';
                ToolTip = 'Release the requisition for approval.';
                ApplicationArea = All;
                Image = ReleaseDoc;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::Open;

                trigger OnAction()
                begin
                    Rec.Release();
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                Caption = 'Reopen';
                ToolTip = 'Reopen the requisition for editing.';
                ApplicationArea = All;
                Image = ReOpen;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = (Rec.Status = Rec.Status::"Pending Approval") or (Rec.Status = Rec.Status::Rejected);

                trigger OnAction()
                begin
                    Rec.Reopen();
                    CurrPage.Update(false);
                end;
            }
            action(Approve)
            {
                Caption = 'Approve';
                ToolTip = 'Approve the requisition.';
                ApplicationArea = All;
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::"Pending Approval";

                trigger OnAction()
                begin
                    Rec.Approve();
                    CurrPage.Update(false);
                    Message('Requisition approved and pre-encumbrance entries created.');
                end;
            }
            action(Reject)
            {
                Caption = 'Reject';
                ToolTip = 'Reject the requisition.';
                ApplicationArea = All;
                Image = Reject;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::"Pending Approval";

                trigger OnAction()
                begin
                    Rec.Reject();
                    CurrPage.Update(false);
                end;
            }
            action(CheckBudget)
            {
                Caption = 'Check Budget';
                ToolTip = 'Validate all lines against the budget.';
                ApplicationArea = All;
                Image = CalculateCost;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    CheckAllLineBudgets();
                end;
            }
            action(CreatePurchaseOrder)
            {
                Caption = 'Create Purchase Order';
                ToolTip = 'Create a Purchase Order from this requisition.';
                ApplicationArea = All;
                Image = MakeOrder;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::Approved;

                trigger OnAction()
                begin
                    CreatePurchOrder();
                end;
            }
        }
        area(Navigation)
        {
            action(CommitmentEntries)
            {
                Caption = 'Commitment Entries';
                ToolTip = 'View pre-encumbrance entries for this requisition.';
                ApplicationArea = All;
                Image = EntriesList;
                RunObject = page NGT_BudgetCommitmentEntries;
                RunPageLink = "Source Type" = const("Purchase Requisition"), "Source No." = field("No.");
            }
            action(BudgetDashboard)
            {
                Caption = 'Budget Dashboard';
                ToolTip = 'Open the budget statistics dashboard.';
                ApplicationArea = All;
                Image = Statistics;
                RunObject = page NGT_BudgetStatisticsDashboard;
            }
        }
    }

    var
        StatusStyle: Text;
        BudgetStatusStyle: Text;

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
        case Rec.Status of
            Rec.Status::Open:
                StatusStyle := 'Standard';
            Rec.Status::"Pending Approval":
                StatusStyle := 'Attention';
            Rec.Status::Approved:
                StatusStyle := 'Favorable';
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';
            Rec.Status::Converted:
                StatusStyle := 'Subordinate';
        end;

        case Rec."Budget Check Status" of
            Rec."Budget Check Status"::Passed:
                BudgetStatusStyle := 'Favorable';
            Rec."Budget Check Status"::Failed:
                BudgetStatusStyle := 'Unfavorable';
            Rec."Budget Check Status"::Warning:
                BudgetStatusStyle := 'Attention';
            else
                BudgetStatusStyle := 'Standard';
        end;
    end;

    local procedure CheckAllLineBudgets()
    var
        RequisitionLine: Record NGT_PurchRequisitionLine;
        BudgetControlUtility: Codeunit NGT_BudgetControlUtility;
        PassedCount: Integer;
        FailedCount: Integer;
        WarningCount: Integer;
    begin
        if not BudgetControlUtility.IsBudgetControlEnabled() then begin
            Message('Budget control is not enabled.');
            exit;
        end;

        RequisitionLine.SetRange("Document No.", Rec."No.");
        RequisitionLine.SetFilter("Line Amount", '<>0');
        if RequisitionLine.FindSet() then
            repeat
                // Simplified budget check for requisitions
                case RequisitionLine."Budget Check Status" of
                    RequisitionLine."Budget Check Status"::Passed:
                        PassedCount += 1;
                    RequisitionLine."Budget Check Status"::Failed:
                        FailedCount += 1;
                    RequisitionLine."Budget Check Status"::Warning:
                        WarningCount += 1;
                end;
            until RequisitionLine.Next() = 0;

        if FailedCount > 0 then begin
            Rec."Budget Check Status" := Rec."Budget Check Status"::Failed;
            Rec."Budget Check Message" := StrSubstNo('%1 line(s) failed budget check.', FailedCount);
        end else if WarningCount > 0 then begin
            Rec."Budget Check Status" := Rec."Budget Check Status"::Warning;
            Rec."Budget Check Message" := StrSubstNo('%1 line(s) have budget warnings.', WarningCount);
        end else begin
            Rec."Budget Check Status" := Rec."Budget Check Status"::Passed;
            Rec."Budget Check Message" := 'All lines passed budget check.';
        end;

        Rec.Modify(false);
        CurrPage.Update(false);

        Message(Rec."Budget Check Message");
    end;

    local procedure CreatePurchOrder()
    var
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        RequisitionLine: Record NGT_PurchRequisitionLine;
        LineNo: Integer;
    begin
        if Rec.Status <> Rec.Status::Approved then
            Error('Only approved requisitions can be converted to purchase orders.');

        PurchaseHeader.Init();
        PurchaseHeader."Document Type" := PurchaseHeader."Document Type"::Order;
        PurchaseHeader.Insert(true);

        if Rec."Vendor No." <> '' then
            PurchaseHeader.Validate("Buy-from Vendor No.", Rec."Vendor No.");
        if Rec."Location Code" <> '' then
            PurchaseHeader.Validate("Location Code", Rec."Location Code");
        PurchaseHeader.Modify(true);

        LineNo := 10000;
        RequisitionLine.SetRange("Document No.", Rec."No.");
        RequisitionLine.SetFilter(Type, '<>%1', RequisitionLine.Type::" ");
        if RequisitionLine.FindSet() then
            repeat
                PurchaseLine.Init();
                PurchaseLine."Document Type" := PurchaseHeader."Document Type";
                PurchaseLine."Document No." := PurchaseHeader."No.";
                PurchaseLine."Line No." := LineNo;
                PurchaseLine.Insert(true);

                case RequisitionLine.Type of
                    RequisitionLine.Type::"G/L Account":
                        PurchaseLine.Validate(Type, PurchaseLine.Type::"G/L Account");
                    RequisitionLine.Type::Item:
                        PurchaseLine.Validate(Type, PurchaseLine.Type::Item);
                end;

                PurchaseLine.Validate("No.", RequisitionLine."No.");
                PurchaseLine.Validate(Quantity, RequisitionLine.Quantity);
                PurchaseLine.Validate("Direct Unit Cost", RequisitionLine."Unit Cost");
                PurchaseLine."Shortcut Dimension 1 Code" := RequisitionLine."Shortcut Dimension 1 Code";
                PurchaseLine."Shortcut Dimension 2 Code" := RequisitionLine."Shortcut Dimension 2 Code";
                PurchaseLine.Modify(true);

                LineNo += 10000;
            until RequisitionLine.Next() = 0;

        Rec.Status := Rec.Status::Converted;
        Rec."Purchase Order No." := PurchaseHeader."No.";
        Rec.Modify(true);

        // Reverse pre-encumbrance entries (will be replaced by encumbrance when PO is released)
        ReversePreEncumbranceEntries();

        if Confirm('Purchase Order %1 created. Do you want to open it?', true, PurchaseHeader."No.") then
            Page.Run(Page::"Purchase Order", PurchaseHeader);
    end;

    local procedure ReversePreEncumbranceEntries()
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
        NewEntry: Record NGT_BudgetCommitmentEntry;
        EntryNo: Integer;
    begin
        BudgetCommitmentEntry.LockTable();
        if BudgetCommitmentEntry.FindLast() then
            EntryNo := BudgetCommitmentEntry."Entry No."
        else
            EntryNo := 0;

        BudgetCommitmentEntry.SetRange("Source Type", BudgetCommitmentEntry."Source Type"::"Purchase Requisition");
        BudgetCommitmentEntry.SetRange("Source No.", Rec."No.");
        BudgetCommitmentEntry.SetRange("Entry Type", BudgetCommitmentEntry."Entry Type"::PreEncumbrance);
        BudgetCommitmentEntry.SetRange(Reversed, false);

        if BudgetCommitmentEntry.FindSet() then
            repeat
                EntryNo += 1;
                NewEntry := BudgetCommitmentEntry;
                NewEntry."Entry No." := EntryNo;
                NewEntry.Amount := -BudgetCommitmentEntry.Amount;
                NewEntry.Reversed := true;
                NewEntry."Reversal Entry No." := BudgetCommitmentEntry."Entry No.";
                NewEntry.Description := 'Reversed - Converted to PO';
                NewEntry.Insert(true);

                BudgetCommitmentEntry.Reversed := true;
                BudgetCommitmentEntry."Reversal Entry No." := EntryNo;
                BudgetCommitmentEntry.Modify(true);
            until BudgetCommitmentEntry.Next() = 0;
    end;
}
