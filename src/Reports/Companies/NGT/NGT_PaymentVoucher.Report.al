report 60159 "COM_NGT_PaymentVoucher"
{
    DefaultLayout = RDLC;
    RDLCLayout = 'src/Reports/Companies/NGT/Layouts/RDLC/NGT_PaymentVoucher.rdlc';
    //WordLayout = 'src/report/layout/NGC_PaymentVoucher.docx';
    Caption = 'Payment Voucher';
    UsageCategory = Documents;
    EnableHyperlinks = true;
    WordMergeDataItem = TempGenJournalLine;

    dataset
    {
        dataitem(TempGenJournalLine; "Gen. Journal Line")
        {
            DataItemTableView = SORTING("Journal Template Name", "Journal Batch Name") WHERE("Source Code" = const('PAYMENTJNL'));
            UseTemporary = true;

            column(CompanyPicture; DummyCompanyInfo.Picture)
            {
            }
            column(CompanyNameKH; CompanyInfo.NameKH)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyVATRegNo; CompanyInfo."VAT Registration No.")
            {
            }
            column(CompanyAddressKH; CompanyInfo.AddressKH)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyEmail; EmailCaptionLbl + CompanyInfo."E-Mail")
            {
            }
            column(CompanyPhone; PhoneCaptionLbl + CompanyInfo."Phone No.")
            {
            }
            column(ReportTitle; ReportTitle)
            {
            }
            column(DocNo_; TempGenJournalLine."Document No.")
            {
            }
            column(PostingDate; TempGenJournalLine."Posting Date")
            {
            }
            column(PayMethCode; TempGenJournalLine."Payment Method Code")
            {
            }
            column(LineNo_; TempGenJournalLine."Line No.")
            {
            }
            //Add BalAccountNo
            column(BalAccountNo; "Bal. Account No.")
            {
            }
            column(GLCode; GLCode)
            {
            }
            column(GLName; GLName)
            {
            }
            //End
            //Add DescriptionGenJnl
            column(DescriptionGenJnl; Description)
            {
            }
            //end
            //Add Original Amount
            column(OriginalAmount; OriginalAmount)
            {
            }
            //end
            dataitem(AppliedVendorEntry; "Vendor Ledger Entry")
            {
                DataItemTableView = SORTING("Entry No.");
                DataItemLinkReference = TempGenJournalLine;
                column(PayToVendor; Vend.Name)
                {
                }
                column(PayToVendorCode; Vend."No.")
                {
                }
                column(VendorContact; Vend.Contact)
                {
                }
                column(RemainingAmount; AppliedVendorEntry."Remaining Amount")
                {
                }
                trigger OnPreDataItem()
                begin
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;
                    LastLineNo := 0;
                    Clear(AppliedVendorEntry);
                    if (TempGenJournalLine."Account Type" = TempGenJournalLine."Account Type"::Vendor) OR (TempGenJournalLine."Bal. Account Type" = TempGenJournalLine."Bal. Account Type"::Vendor) then IF not Vend.GET(TempGenJournalLine."Account No.") then Vend.Get(TempGenJournalLine."Bal. Account No.");
                    SetRange("Vendor No.", Vend."No.");
                    if TempGenJournalLine."Applies-to Doc. No." <> '' then AppliedVendorEntry.SetRange("Document No.", TempGenJournalLine."Applies-to Doc. No.");
                    if TempGenJournalLine."Applies-to ID" <> '' then AppliedVendorEntry.SetRange("Applies-to ID", TempGenJournalLine."Applies-to ID");
                end;

                trigger OnAfterGetRecord()
                var
                begin
                    GetLineDetails(AppliedVendorEntry);
                    CurrencySymbol := GLSetup."Local Currency Symbol";
                    if AppliedVendorEntry."Currency Code" <> '' then if Currency.Get(AppliedVendorEntry."Currency Code") then CurrencySymbol := Currency.Symbol;
                    //Add to show gl namg and gl code
                    if AppliedVendorEntry."Vendor Posting Group" <> '' then
                        if VendPostGroup.Get(AppliedVendorEntry."Vendor Posting Group") then
                            VenGLAccNo := VendPostGroup."Payables Account";
                    if VendPostGroup."Payables Account" <> '' then
                        if GLaccount.Get(VendPostGroup."Payables Account") then
                            VenGLAccName := GLaccount.Name;
                    if FirstLineHasBeenOutput then Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;
                    RemainingAmount := AppliedVendorEntry."Remaining Amount";
                end;
            }
            dataitem(Integer; Integer)
            {
                DataItemTableView = SORTING(Number);

                column(No_; intRowNo)
                {
                }
                column(Description; LineDescription)
                {
                }
                column(AppliedToDocNo; AppliedDocNo)
                {
                }
                //Add 18-01-2025
                column(VenGLAccName; VenGLAccName)
                {
                }
                column(VenGLAccNo; VenGLAccNo)
                {
                }
                column(LineRemainingAmount; RemainingAmount)
                {
                }
                //end
                column(LineAmount; decLineAmount)
                {
                    AutoFormatExpression = AppliedVendorEntry."Currency Code";
                    AutoFormatType = 1;
                }
                column(FormatedLineAmount; FormatedLineAmount)
                {
                    AutoFormatExpression = AppliedVendorEntry."Currency Code";
                    AutoFormatType = 1;
                }
                column(CS; CS)
                {
                }
                trigger OnPreDataItem()
                begin
                    Integer.SetRange(Number, 1, LastLineNo);
                end;

                trigger OnAfterGetRecord()
                begin
                    CS := CurrencySymbol;
                    IF TempRecordBuffer.Get(Integer.Number) THEN begin
                        intRowNo := TempRecordBuffer."Entry No.";
                        LineDescription := TempRecordBuffer."Table Name";
                        AppliedDocNo := TempRecordBuffer."Search Record ID";
                        Evaluate(decLineAmount, TempRecordBuffer."Primary Key Field 1 Value");
                        //Evaluate(RemainingAmount, TempRecordBuffer."Primary Key Field 2 Value");
                        decTotalAmount += decLineAmount;
                    end;
                    if TempRecordBuffer.Get(Integer.Number) then begin
                        Evaluate(RemainingAmount, TempRecordBuffer."Primary Key Field 3 Value");
                    end;
                    FormatedLineAmount := Format(decLineAmount, 0, AutoFormat.ResolveAutoFormat(AutoFormatType::AmountFormat, AppliedVendorEntry."Currency Code"));
                end;
            }
            dataitem(Total; Integer)
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));

                column(TotalAmount; decTotalAmount)
                {
                    AutoFormatExpression = TempGenJournalLine."Currency Code";
                    AutoFormatType = 1;
                }
                column(FormatedTotalAmount; FormatedTotalAmount)
                {
                    AutoFormatExpression = TempGenJournalLine."Currency Code";
                    AutoFormatType = 1;
                }
                column(Cur; CurrencySymbol)
                {
                }
                column(PaymentAmount; decPaymentAmount)
                {
                    AutoFormatExpression = TempGenJournalLine."Currency Code";
                    AutoFormatType = 1;
                }
                column(FormatedPaymentAmount; FormatedPaymentAmount)
                {
                    AutoFormatExpression = TempGenJournalLine."Currency Code";
                    AutoFormatType = 1;
                }
                column(PCS; Paym_CurrSymbol)
                {
                }
                column(Payment_CurrFactor; Format(Paym_CurrFactor))
                {
                }
                column(Status; optStatus)
                {
                }
                column(SenderName; SenderName)
                {
                }
                column(SenderDate; FORMAT(SenderDate, 0, 1))
                {
                }
                column(ApprovedByCaption; ApproverByCaption)
                {
                }
                column(Approver1; ApproverName1)
                {
                }
                column(Approver2; ApproverName2)
                {
                }
                column(approverDate1; FORMAT(ApproverDate1, 0, 1))
                {
                }
                column(approverDate2; FORMAT(ApproverDate2, 0, 1))
                {
                }
                column(BankTransTS; BankTransTS)
                {
                }
                column(CashTS; CashTS)
                {
                }
                column(ChequeTS; ChequeTS)
                {
                }
                trigger OnAfterGetRecord()
                begin
                    FormatedTotalAmount := Format(decTotalAmount, 0, AutoFormat.ResolveAutoFormat(AutoFormatType::AmountFormat, AppliedVendorEntry."Currency Code"));
                    FormatedPaymentAmount := Format(decPaymentAmount, 0, AutoFormat.ResolveAutoFormat(AutoFormatType::AmountFormat, TempGenJournalLine."Currency Code"));
                end;
            }
            trigger OnPreDataItem()
            var
                LrecGenJnlLine: Record "Gen. Journal Line";
                FilterMustNotBeBlank: Label '%1 filter must not be blank', Comment = '%1 = Filter name';
            begin
                case optFilter of
                    optFilter::Batch:
                        if JnlBatchName = '' then
                            Error(StrSubstNo(FilterMustNotBeBlank, 'Journal Batch Name'));
                    optFilter::"Posting Date":
                        if DateFilter = 0D then
                            Error(StrSubstNo(FilterMustNotBeBlank, 'Posting Date'));
                    optFilter::"Document No.":
                        if DocNoFilter = '' then
                            Error(StrSubstNo(FilterMustNotBeBlank, 'Document No.'));
                end;
                FirstLineHasBeenOutput := false;
                TempGenJournalLine.DeleteAll();
                Clear(LrecGenJnlLine);
                LrecGenJnlLine.SetCurrentKey("Journal Template Name", "Journal Batch Name", "Line No.");
                LrecGenJnlLine.SetRange("Source Code", SourceCode."Payment Journal");
                if LrecGenJnlLine.FindSet() then
                    repeat
                        IF ((LrecGenJnlLine."Account Type" = LrecGenJnlLine."Account Type"::Vendor) OR (LrecGenJnlLine."Bal. Account Type" = LrecGenJnlLine."Bal. Account Type"::Vendor)) AND LrecGenJnlLine.IsApplied() THEN BEGIN
                            clear(TempGenJournalLine);
                            TempGenJournalLine.SetRange("Journal Template Name", LrecGenJnlLine."Journal Template Name");
                            TempGenJournalLine.SetRange("Journal Batch Name", LrecGenJnlLine."Journal Batch Name");
                            //Chang From "Document No." to "Line No." 
                            TempGenJournalLine.SetRange("Line No.", LrecGenJnlLine."Line No.");
                            //end
                            if not TempGenJournalLine.FindFirst() then begin
                                TempGenJournalLine.Init();
                                TempGenJournalLine.TransferFields(LrecGenJnlLine);
                                TempGenJournalLine.Insert();
                            end;
                        END;
                    until LrecGenJnlLine.Next() = 0;
                Clear(TempGenJournalLine);
                case optFilter of
                    optFilter::Batch:
                        TempGenJournalLine.SetRange("Journal Batch Name", JnlBatchName);
                    optFilter::"Posting Date":
                        TempGenJournalLine.SetRange("Posting Date", DateFilter);
                    optFilter::"Document No.":
                        TempGenJournalLine.SetFilter("Document No.", DocNoFilter);
                end;
            end;

            trigger OnAfterGetRecord()
            var
                LrecGenJnlLine: Record "Gen. Journal Line";
                Utility: Codeunit Utility;
            begin
                BankTransTS := 0;
                CashTS := 0;
                ChequeTS := 0;
                PayMeth.Get(TempGenJournalLine."Payment Method Code");
                if TempGenJournalLine."Payment Method Code" <> '' then begin
                    if "Payment Method Code" = 'BANK TRANS' then
                        BankTransTS := 1;
                    if "Payment Method Code" = 'CASH' then
                        CashTS := 1;
                    if "Payment Method Code" = 'CHEQUE' then
                        ChequeTS := 1;
                end;

                decTotalAmount := 0;
                PrePaymentPercentage := 0;
                decPaymentAmount := 0;
                Paym_CurrSymbol := GLSetup."Local Currency Symbol";
                Paym_CurrFactor := 1;

                if TempGenJournalLine."Currency Code" <> '' then begin
                    if Currency.Get(TempGenJournalLine."Currency Code") then Paym_CurrSymbol := Currency.Symbol;
                    Paym_CurrFactor := TempGenJournalLine."Currency Factor";
                end;
                // if pay
                Clear(LrecGenJnlLine);
                LrecGenJnlLine.SetRange("Journal Template Name", TempGenJournalLine."Journal Template Name");
                LrecGenJnlLine.SetRange("Journal Batch Name", TempGenJournalLine."Journal Batch Name");
                LrecGenJnlLine.SetRange("Document No.", TempGenJournalLine."Document No.");
                if LrecGenJnlLine.FindSet() then
                    repeat
                        // Chang From "LrecGenJnlLine" To "TempGenJournalLine" and Remove "+=" to ":="
                        decPaymentAmount := TempGenJournalLine."Debit Amount";
                    //end
                    until LrecGenJnlLine.Next() = 0;
                TempRecordBuffer.DeleteAll();
                GetApprovalStatus(TempGenJournalLine);
                SenderDate := system.DT2DATE(SenderDateTime);
                ApproverDate1 := system.DT2DATE(ApproverDateTime1);
                ApproverDate2 := system.DT2DATE(ApproverDateTime2);

                if "Bal. Account Type" = "Bal. Account Type"::"Bank Account" then begin
                    if "Bal. Account No." <> '' then begin
                        if Utility.GetBankAccount("Bal. Account No.", BankAccPostingGroup) then begin
                            GLCode := BankAccPostingGroup."G/L Account No.";
                            if GLaccount.Get(GLCode) then
                                GLName := GLaccount.Name
                        end
                    end;
                end;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group("Filter Options")
                {
                    field("Print by"; optFilter)
                    {
                        Caption = 'Print by';
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            bolByBatch := false;
                            bolByPostingDate := false;
                            bolByDocNo := false;
                            case optFilter of
                                optFilter::Batch:
                                    begin
                                        bolByBatch := true;
                                        DocNoFilter := '';
                                        DateFilter := 0D;
                                    end;
                                optFilter::"Posting Date":
                                    begin
                                        bolByPostingDate := true;
                                        JnlBatchName := '';
                                        DocNoFilter := '';
                                    end;
                                optFilter::"Document No.":
                                    begin
                                        bolByDocNo := true;
                                        JnlBatchName := '';
                                        DateFilter := 0D;
                                    end;
                            end;
                        end;
                    }
                    group(Batch)
                    {
                        Visible = bolByBatch;
                        Caption = 'Filter by Batch';

                        field(BatchName; JnlBatchName)
                        {
                            Caption = 'Journal Batch Name';
                            ApplicationArea = All;
                            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = const('PAYMENTS'));
                        }
                    }
                    group(PostingDate)
                    {
                        Visible = bolByPostingDate;
                        Caption = 'Filter by Posting Date';

                        field(PostingDateFilter; DateFilter)
                        {
                            Caption = 'Posting Date';
                            ApplicationArea = All;
                        }
                    }
                    group(Doc)
                    {
                        Visible = bolByDocNo;
                        Caption = 'Filter by Document No./s';

                        field(DocFilter; DocNoFilter)
                        {
                            Caption = 'Document No./s';
                            ApplicationArea = All;
                        }
                    }
                }
            }
        }
        actions
        {
        }
        trigger OnOpenPage()
        begin
            bolByBatch := true;
            JnlBatchName := TempGenJournalLine.GetFilter("Journal Batch Name");
        end;
    }
    trigger OnInitReport()
    begin
        CompanyInfo.SetAutoCalcFields(Picture);
        CompanyInfo.Get();
        GLSetup.Get();
        SourceCode.Get();
        IF CountryRegion.Get(CompanyInfo."Country/Region Code") then;
        CompanyAddress := CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City;
        ReportTitle := 'Payment Voucher';
    end;

    var
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        GLentry: Record "G/L Entry";
        GLaccount: Record "G/L Account";
        GLAccNo: Code[20];
        GLAccName: Text[100];
        VenGLAccNo: Code[20];
        VenGLAccName: Text[100];
        RemainingAmount: Decimal;
        VendPostGroup: Record "Vendor Posting Group";
        BankAccount: Record "Bank Account";
        BankAccPostingGroup: Record "Bank Account Posting Group";
        GLCode: Code[35];
        GLName: Text[50];
        Vend: Record Vendor;
        Currency: Record Currency;
        CountryRegion: Record "Country/Region";
        SourceCode: Record "Source Code Setup";
        PurchInvHeader: Record "Purch. Inv. Header";
        PurchInvLine: Record "Purch. Inv. Line";
        TempRecordBuffer: Record "Record Buffer" temporary;
        CompanyAddress: Text[250];
        CurrencySymbol: Text[10];
        ReportTitle: Text[30];
        BankTransTS: integer;
        CashTS: integer;
        ChequeTS: integer;
        PayMeth: Record "Payment Method";
        optFilter: Option Batch,"Posting Date","Document No.";
        JnlBatchName: Code[10];
        DateFilter: Date;
        DocNoFilter: Text[100];
        //[InDataSet]
        bolByBatch: Boolean;
        //[InDataSet]
        bolByPostingDate: Boolean;
        //[InDataSet]
        bolByDocNo: Boolean;
        PrePaymentPercentage: Decimal;
        PhoneCaptionLbl: Label 'Phone: ';
        EmailCaptionLbl: Label 'Email: ';
        LineDescription: Text[100];
        AppliedDocNo: Text[100];
        decLineAmount: Decimal;
        FormatedLineAmount: Text;
        decTotalAmount: Decimal;
        FormatedTotalAmount: Text;
        intRowNo: Integer;
        LastLineNo: Integer;
        CS: Text[10];
        FirstLineHasBeenOutput: Boolean;
        Paym_CurrSymbol: Text[10];
        Paym_CurrFactor: Decimal;
        decPaymentAmount: Decimal;
        FormatedPaymentAmount: Text;
        SenderName: Code[50];
        SenderDateTime: DateTime;
        SenderDate: Date;
        ApproverByCaption: Text[50];
        ApproverName1: Code[50];
        ApproverDateTime1: DateTime;
        ApproverName2: Code[50];
        ApproverDateTime2: DateTime;
        ApproverDate1: Date;
        ApproverDate2: Date;
        optStatus: Option Canceled,Draft,Pending_Approval1,Pending_Approval2,Approved;
        AutoFormat: Codeunit "Auto Format";
        AutoFormatType: Enum "Auto Format";
        FormatedRemainingAmount: Text[100];
        VendorLedgerEntry: Record "Vendor Ledger Entry";

    local procedure GetLineDetails(parAppliedEntries: Record "Vendor Ledger Entry")
    begin
        PrePaymentPercentage := 1;
        parAppliedEntries.CalcFields("Original Amount");
        if ABS(parAppliedEntries."Amount to Apply") < ABS(parAppliedEntries."Original Amount") then PrePaymentPercentage := ABS(parAppliedEntries."Amount to Apply" / parAppliedEntries."Original Amount");
        case parAppliedEntries."Source Code" of
            SourceCode.Purchases:
                begin
                    //Get Line details in Posted Purchase Invoice
                    If PurchInvHeader.Get(parAppliedEntries."Document No.") then begin
                        Clear(PurchInvLine);
                        PurchInvLine.SetRange("Document No.", PurchInvHeader."No.");
                        if PurchInvLine.FindSet() then
                            repeat
                                if PurchInvLine."No." <> '' then begin
                                    LastLineNo += 1;
                                    TempRecordBuffer.Init();
                                    TempRecordBuffer."Entry No." := LastLineNo;
                                    TempRecordBuffer."Table Name" := PurchInvLine.Description;
                                    TempRecordBuffer."Search Record ID" := PurchInvLine."Document No.";
                                    TempRecordBuffer."Primary Key Field 1 Value" := Format(Round((PurchInvLine."Amount Including VAT" - PurchInvLine."Line Discount Amount" - PurchInvLine."Inv. Discount Amount") * PrePaymentPercentage, 0.0000000001));
                                    // Sum Total Line Amount
                                    PurchInvLine.CalcSums("Amount Including VAT");
                                    TempRecordBuffer."Primary Key Field 2 Value" := Format(PurchInvLine."Amount Including VAT");
                                    //End
                                    TempRecordBuffer."Primary Key Field 3 Value" := Format(parAppliedEntries."Remaining Amount");
                                    TempRecordBuffer.Insert();
                                end;
                            until PurchInvLine.Next() = 0;
                    end;
                end;
            SourceCode."General Journal":
                begin
                    //Get Line details in Vendor Ledger Entry
                    LastLineNo += 1;
                    TempRecordBuffer.Init();
                    TempRecordBuffer."Entry No." := LastLineNo;
                    TempRecordBuffer."Table Name" := parAppliedEntries.Description;
                    TempRecordBuffer."Search Record ID" := parAppliedEntries."Document No.";
                    TempRecordBuffer."Primary Key Field 1 Value" := Format(abs(Round(parAppliedEntries."Amount to Apply" * PrePaymentPercentage, 0.01)));
                    TempRecordBuffer.Insert();
                end;
        end;
    end;

    local procedure GetApprovalStatus(parTempGenJnlLine: Record "Gen. Journal Line")
    var
        ApprovalEntry: Record "Approval Entry";
        GenJnlBatch: Record "Gen. Journal Batch";
    begin
        optStatus := optStatus::Draft;
        SenderName := '';
        ApproverByCaption := '';
        ApproverName1 := '';
        ApproverName2 := '';
        GenJnlBatch.Get(parTempGenJnlLine."Journal Template Name", parTempGenJnlLine."Journal Batch Name");
        Clear(ApprovalEntry);
        ApprovalEntry.SetCurrentKey("Entry No.", "Table ID", "Document Type", "Document No.", "Sequence No.", "Record ID to Approve");
        ApprovalEntry.SetFilter("Table ID", '%1|%2', DATABASE::"Gen. Journal Batch", DATABASE::"Gen. Journal Line");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1|%2', GenJnlBatch.RecordId, parTempGenJnlLine.RecordId);
        ApprovalEntry.SetRange("Related to Change", false);
        if ApprovalEntry.Findset() then begin
            repeat
                SenderName := ApprovalEntry."Sender ID";
                SenderDateTime := ApprovalEntry."Date-Time Sent for Approval";

                if ApprovalEntry."Sequence No." = 1 then begin
                    ApproverName1 := ApprovalEntry."Last Modified By User ID";
                    ApproverDateTime1 := ApprovalEntry."Last Date-Time Modified";
                end;
                if ApprovalEntry."Sequence No." = 2 then begin
                    ApproverName2 := ApprovalEntry."Last Modified By User ID";
                    ApproverDateTime2 := ApprovalEntry."Last Date-Time Modified";
                end;

                if ApprovalEntry.Status = ApprovalEntry.Status::Approved then begin
                    optStatus := optStatus::Approved;
                    //ApproverByCaption := 'Approved by:';

                    if ApprovalEntry."Sequence No." = 1 then begin
                        ApproverName1 := ApprovalEntry."Last Modified By User ID";
                        ApproverDateTime1 := ApprovalEntry."Last Date-Time Modified";
                    end;
                    if ApprovalEntry."Sequence No." = 2 then begin
                        ApproverName2 := ApprovalEntry."Last Modified By User ID";
                        ApproverDateTime2 := ApprovalEntry."Last Date-Time Modified";
                    end;
                    if ApproverName2 = '' then begin
                        ApproverName2 := ApproverName1;
                        ApproverDateTime2 := ApproverDateTime1;
                    end;
                end

                else if ApprovalEntry.Status in [ApprovalEntry.Status::Open] then begin
                    optStatus := optStatus::Pending_Approval1;

                    if ApprovalEntry."Sequence No." = 1 then begin
                        ApproverName1 := 'Pending_Approval1';
                        ApproverDateTime1 := 0DT;
                    end;
                    if ApprovalEntry."Sequence No." = 2 then begin
                        ApproverName2 := 'Pending_Approval2';
                        ApproverDateTime2 := 0DT;
                    end;
                end

                else if ApprovalEntry.Status in [ApprovalEntry.Status::Created] then begin
                    optStatus := optStatus::Pending_Approval2;

                    if ApprovalEntry."Sequence No." = 1 then begin
                        ApproverName1 := 'Pending_Approval1';
                        ApproverDateTime1 := 0DT;
                    end;

                    if ApprovalEntry."Sequence No." = 2 then begin
                        ApproverName2 := 'Pending_Approval2';
                        ApproverDateTime2 := 0DT;
                    end;
                end

                else if ApprovalEntry.Status = ApprovalEntry.Status::Canceled then begin
                    optStatus := optStatus::Canceled;
                    SenderName := 'Canceled';
                    ApproverName1 := '';
                    ApproverDateTime1 := 0DT;
                    ApproverName2 := '';
                    ApproverDateTime2 := 0DT;
                end;
            until ApprovalEntry.next() = 0;
        end;

    end;
}
