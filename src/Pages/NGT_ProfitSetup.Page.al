//Cloud logic Clone
page 50146 "Profit Setup"
{
    ApplicationArea = all;
    PageType = List;
    UsageCategory = Administration;
    Caption = 'Profit Tax Setup';
    SourceTable = "Profit Tax Setup";
    layout
    {
        area(content)
        {
            group(General)
            {
                field(ProfitTaxRate; Rec.ProfitTaxRate)
                {
                }
                field("Payable Profit Tax Account"; Rec."Payable Profit Tax Account")
                {
                }
                field("Expense Profit Tax Account"; Rec."Expense Profit Tax Account")
                {
                }
            }
        }
    }
}