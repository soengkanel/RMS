pageextension 50159 "NGT_CustomerList" extends "Customer List"
{
    layout
    {
        addafter("Name 2")
        {
            field(Address62480; Rec.Address)
            {
                ApplicationArea = All;
            }
            field("Address 269250"; Rec."Address 2")
            {
                ApplicationArea = All;
            }
        }
        modify("Name 2")
        {
            Visible = true;
        }
    }
    actions
    {
        addafter("Sales Statistics")
        {
            action("Customer Sales Report by Date")
            {
                ApplicationArea = All;
                Image = Report;
                Promoted = true;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Report.run(REPORT::NGT_CustomerSalesReportbyDate)
                end;
            }
        }
        addafter(Statement)
        {
            action(NGC_Statement)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Statement';
                Image = "Report";
                ToolTip = 'View a list of a customer''s transactions for a selected period, for example, to send to the customer at the close of an accounting period. You can choose to have all overdue balances displayed regardless of the period specified, or you can choose to include an aging band.';

                trigger OnAction()
                var
                    CustomReportSelection: Record "Custom Report Selection";
                    Customer: Record Customer;
                    NG_Statement: Report NGT_StatementOfAccount;
                    CustStatement: Report "Customer Statement";
                begin
                    Clear(Customer);
                    Customer.SetRange("No.", Rec."No.");
                    Clear(CustomReportSelection);
                    CustomReportSelection.SetRange("Source Type", Database::Customer);
                    CustomReportSelection.SetRange("Source No.", Rec."No.");
                    CustomReportSelection.SetRange(Usage, CustomReportSelection.Usage::"C.Statement");
                    if CustomReportSelection.FindFirst() then begin
                        NG_Statement.SetTableView(Customer);
                        NG_Statement.Run();
                    end
                    else
                        Report.Run(Report::"Customer Statement");
                end;
            }
        }
        modify(Statement)
        {
            Visible = false;
        }
    }
}
