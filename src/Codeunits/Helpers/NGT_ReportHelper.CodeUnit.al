codeunit 53503 "NGT_ReportHelper"
{
    procedure RunVoucherReport(GenJnlLine: Record "Gen. Journal Line"; CompanyName: Text; Rec: Record "Gen. Journal Line"; IsPv: Boolean)
    var
        ReportID: Integer;
    begin
        if CompanyName = 'NGT' then
            if IsPv then ReportID := Report::COM_NGT_PaymentVoucher else ReportID := Report::COM_NGT_ReceiveVoucher
        else
            if IsPv then ReportID := Report::NGT_PaymentVoucher else ReportID := Report::NGT_ReceiveVoucher;
        RunReport(ReportID, GenJnlLine, Rec);
    end;

    local procedure RunReport(ReportID: Integer; var GenJnlLine: Record "Gen. Journal Line"; Rec: Record "Gen. Journal Line")
    begin
        Clear(GenJnlLine);
        GenJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");

        Report.Run(ReportID, true, false, GenJnlLine);
    end;

}
