pageextension 50150 "CustomerCard" extends "Customer Card"
{
    layout
    {
        addafter(Name)
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addafter("Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
        modify("Name 2")
        {
            Visible = false;
        }
        addbefore("No.")
        {
            field("FOCCustomer"; Rec."FOCCustomer")
            {
                ApplicationArea = Basic;
                Caption = 'FOC Customer';
                trigger OnValidate()
                begin
                    IsMandatory := Rec."FOCCustomer"; // Update the mandatory flag
                    CurrPage.Update(true); // Refresh the page to reflect changes
                end;
            }
        }
        modify("Customer Price Group")
        {
            ApplicationArea = Basic, Suite;
            Importance = Promoted;
            ShowMandatory = IsMandatory; // Dynamically show mandatory (*)
            ToolTip = 'Specifies the price group assigned to the customer.';
        }

    }
    actions
    {
        addafter("Report Statement")
        {
            action(NGC_Statement)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Statement';
                Image = "Report";
                Promoted = true;
                PromotedCategory = Category8;
                ToolTip = 'View a list of a customer''s transactions for a selected period, for example, to send to the customer at the close of an accounting period. You can choose to have all overdue balances displayed regardless of the period specified, or you can choose to include an aging band.';

                trigger OnAction()
                var
                    CustomReportSelection: Record "Custom Report Selection";
                    Customer: Record Customer;
                    NG_Statement: Report NGT_StatementOfAccount;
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
        modify("Report Statement")
        {
            Visible = false;
        }
    }
    var
        IsMandatory: Boolean;
}