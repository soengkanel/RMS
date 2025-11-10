pageextension 50189 "NGT_GeneralJournal" extends "General Journal"
{
    layout
    {
        addfirst(Control1)
        {
            field("Line No."; Rec."Line No.")
            {
                ApplicationArea = All;
            }
            /*field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies a WHT Bus. Posting Group';
            }
            field("WHT Product Posting Group"; Rec."WHT Product Posting Group")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies a WHT Product Posting Group';
            }*/
        }
    }
    actions
    {
        addfirst("&Line")
        {
            action("Print Journal Voucher")
            {
                ApplicationArea = All;
                Caption = 'Print Journal Voucher';
                Image = PrintVoucher;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category9;
                ToolTip = 'Print a journal voucher. A report request window opens where you can specify what to include on the print-out.';

                trigger OnAction()
                var
                    GenJnlLine: Record "Gen. Journal Line";
                    JournalVoucher: Report "General Journal - Test";
                begin
                    Clear(GenJnlLine);
                    GenJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    GenJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    JournalVoucher.SetTableView(GenJnlLine);
                    JournalVoucher.Run();
                end;
            }
        }
    }
}
