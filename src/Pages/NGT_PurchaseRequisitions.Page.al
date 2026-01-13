/// <summary>
/// List page for Purchase Requisitions.
/// </summary>
page 64312 NGT_PurchaseRequisitions
{
    Caption = 'Purchase Requisitions';
    PageType = List;
    SourceTable = NGT_PurchaseRequisition;
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = NGT_PurchaseRequisition;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Requisitions)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the requisition number.';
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
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total amount of the requisition.';
                }
                field("Budget Check Status"; Rec."Budget Check Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the overall budget check status.';
                    StyleExpr = BudgetStatusStyle;
                }
                field("Purchase Order No."; Rec."Purchase Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the created purchase order number.';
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
            action(NewRequisition)
            {
                Caption = 'New';
                ToolTip = 'Create a new purchase requisition.';
                ApplicationArea = All;
                Image = NewDocument;
                Promoted = true;
                PromotedCategory = New;
                PromotedIsBig = true;
                RunObject = page NGT_PurchaseRequisition;
                RunPageMode = Create;
            }
        }
        area(Navigation)
        {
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
}
