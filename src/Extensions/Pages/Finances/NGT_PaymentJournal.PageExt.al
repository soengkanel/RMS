pageextension 50168 "NGT_PaymentJournal" extends "Payment Journal"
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
        addlast("P&osting")
        {
            action("Print Payment Voucher")
            {
                ApplicationArea = All;
                Caption = 'Print Payment Voucher';
                Image = PrintVoucher;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category8;
                ToolTip = 'Print a payment voucher. A report request window opens where you can specify what to include on the print-out.';

                trigger OnAction()
                var
                    GenJnlLine: Record "Gen. Journal Line";
                    NGT_ReportHelper: Codeunit "NGT_ReportHelper";
                begin
                    NGT_ReportHelper.RunVoucherReport(GenJnlLine, COMPANYNAME, Rec, true);
                end;
            }
        }
    }
}
