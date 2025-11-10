codeunit 50150 "NGT_EventMgmt"
{

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnBeforePostSalesDoc, '', false, false)]
    local procedure OnBeforePostSalesDoc(var SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; PreviewMode: Boolean; var HideProgressWindow: Boolean; var IsHandled: Boolean)
    var
        Customer: Record Customer;
        SalesSetup: Record "Sales & Receivables Setup";
    //Usage: Enum "Report Selection Usage";
    begin
        if PreviewMode then
            exit;

        SalesSetup.Get;
        if (SalesHeader."Document Type" in [SalesHeader."Document Type"::Order, SalesHeader."Document Type"::Invoice]) and (SalesHeader."Sell-to Customer No." <> '') then begin
            Customer.Get(SalesHeader."Sell-to Customer No.");
            if (Customer."VAT Registration No." = '') then begin
                SalesSetup.Testfield("Posted Comm Invoice Nos.");
                SalesHeader."Posting No. Series" := SalesSetup."Posted Comm Invoice Nos.";
            end else begin
                SalesSetup.Testfield("Posted Invoice Nos.");
                SalesHeader."Posting No. Series" := SalesSetup."Posted Invoice Nos.";
            end;
        end;

        if (SalesHeader."Document Type" in [SalesHeader."Document Type"::"Return Order", SalesHeader."Document Type"::"Credit Memo"]) and (SalesHeader."Sell-to Customer No." <> '') then begin
            Customer.Get(SalesHeader."Sell-to Customer No.");
            if (Customer."VAT Registration No." = '') then begin
                SalesSetup.Testfield("Posted Comm Credit Memo Nos.");
                SalesHeader."Posting No. Series" := SalesSetup."Posted Comm Credit Memo Nos.";
            end else begin
                SalesSetup.Testfield("Posted Credit Memo Nos.");
                SalesHeader."Posting No. Series" := SalesSetup."Posted Credit Memo Nos.";
            end;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure OnSubstituteReport(ReportId: Integer; var NewReportId: Integer)
    begin
        case ReportId of
            Report::"Standard Sales - Credit Memo":
                NewReportId := Report::NGT_TaxSalesCreditMemo;
        end
    end;

    procedure PrintToWord(LayoutCode: Code[20]; ReportID: Integer; ReportName: Text[250]; RecToPrint: RecordRef)
    var
        ReportLayoutSelectionLocal: Record "Report Layout Selection";
        TempBlob: Codeunit "Temp Blob";
        FileManagement: Codeunit "File Management";
        OStream: OutStream;
    begin
        Clear(OStream);
        ReportLayoutSelectionLocal.SetTempLayoutSelected(LayoutCode);
        TempBlob.CreateOutStream(OStream);
        Report.SaveAs(ReportID, '', ReportFormat::Word, OStream, RecToPrint);
        FileManagement.BLOBExport(TempBlob, ReportName + '.docx', true);
        ReportLayoutSelectionLocal.SetTempLayoutSelected('');
    end;

    local procedure ValidateAccountNo(AccType: Enum "Gen. Journal Account Type"; AccNo: Code[20]): Boolean
    var
        GLAccount: Record "G/L Account";
        Customer: Record Customer;
        Vendor: Record Vendor;
        BankAccount: Record "Bank Account";
        Employee: Record Employee;
        FixedAsset: Record "Fixed Asset";
        ICPartner: Record "IC Partner";
    begin
        case AccType of
            AccType::"G/L Account":
                if not GLAccount.Get(AccNo) then
                    exit(false);
            AccType::Customer:
                if not Customer.Get(AccNo) then
                    exit(false);
            AccType::Vendor:
                if not Vendor.Get(AccNo) then
                    exit(false);
            AccType::"Bank Account":
                if not BankAccount.Get(AccNo) then
                    exit(false);
            AccType::Employee:
                if not Employee.Get(AccNo) then
                    exit(false);
            AccType::"Fixed Asset":
                if not FixedAsset.Get(AccNo) then
                    exit(false);
            AccType::"IC Partner":
                if not ICPartner.Get(AccNo) then
                    exit(false);
        end;
        exit(true);
    end;

    local procedure SetJournalDocumentNoFromPurchaseHeader(
    var GenJnlLine: Record "Gen. Journal Line";
    PurchaseHeader: Record "Purchase Header";
    DefaultDocNo: Code[20])
    begin
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order,
            PurchaseHeader."Document Type"::Invoice:
                GenJnlLine."Document No." := PurchaseHeader."No.";
            else
                GenJnlLine."Document No." := DefaultDocNo;
        end;
    end;
}

