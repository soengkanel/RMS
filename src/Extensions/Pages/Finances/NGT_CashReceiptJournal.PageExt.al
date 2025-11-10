pageextension 50187 "NGT_CashReceiptJournal" extends "Cash Receipt Journal"
{
    layout
    {
        addfirst(Control1)
        {
            field("Line No."; Rec."Line No.")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addfirst("P&osting")
        {
            action("Print Receive Voucher")
            {
                ApplicationArea = All;
                Caption = 'Print Receive Voucher';
                Image = PrintVoucher;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category6;
                ToolTip = 'Print a receipt voucher. A report request window opens where you can specify what to include on the print-out.';

                trigger OnAction()
                var
                    GenJnlLine: Record "Gen. Journal Line";
                    NGT_ReportHelper: Codeunit NGT_ReportHelper;
                begin
                    Clear(GenJnlLine);
                    GenJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    GenJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    NGT_ReportHelper.RunVoucherReport(GenJnlLine, COMPANYNAME, Rec, false);
                end;
            }
        }

    }
}
