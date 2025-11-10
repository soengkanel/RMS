report 60157 "COM_NGT_ReceiveVoucher"
{
    //WordLayout = 'src/Reports/Layouts/Words/NGT_ReceiveVoucher.docx';
    RDLCLayout = 'src/Reports/Companies/NGT/Layouts/RDLC/NGT_ReceiveVoucher.rdlc';
    DefaultLayout = RDLC;
    Caption = 'Receive Voucher';
    UsageCategory = Documents;
    WordMergeDataItem = TempGenJournalLine;

    dataset
    {
        dataitem(TempGenJournalLine; "Gen. Journal Line")
        {
            DataItemTableView = SORTING("Journal Template Name", "Journal Batch Name") WHERE("Source Code" = const('CASHRECJNL'));
            UseTemporary = true;

            column(CompanyPicture; DummyCompanyInfo.Picture)
            {
            }
            column(CompanyNameKH; CompanyInfo.NameKH)
            {
                IncludeCaption = true;
            }
            column(CompanyName; CompanyInfo.Name)
            {
                IncludeCaption = true;
            }
            column(CompanyVATRegNo; CompanyInfo."VAT Registration No.")
            {
                IncludeCaption = true;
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
                IncludeCaption = true;
            }
            column(PostingDate; TempGenJournalLine."Posting Date")
            {
            }
            column(Bal__Account_Type; "Bal. Account Type")
            {
            }
            column(Bal__Account_No_; "Bal. Account No.")
            {
            }
            column(GLCode; GLCode)
            {
            }
            column(GLName; GLName)
            {
            }
            column(Amount; Amount)
            {
            }
            column(DescriptionGenJnl; Description)
            {
            }
            column(CurrencyCode; "Currency Code")
            {
            }
            column(OriginalAmount; OriginalAmount)
            {
            }
            column(OriginalCurrencyCode; OriginalCurrency)
            {
            }
            column(LineNo; "Line No.")
            {
            }
            dataitem(AppliedCustomerEntry; "Cust. Ledger Entry")
            {
                DataItemTableView = SORTING("Entry No.");
                DataItemLinkReference = TempGenJournalLine;

                column(PayToCustomer; Customer.Name)
                {
                    IncludeCaption = true;
                }
                column(CustomerNo; Customer."No.")
                {
                }
                column(CustomerContact; Customer.Contact)
                {
                    IncludeCaption = true;
                }
                trigger OnPreDataItem()
                begin
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;
                    LastLineNo := 0;
                    Clear(AppliedCustomerEntry);
                    if (TempGenJournalLine."Account Type" = TempGenJournalLine."Account Type"::Customer) OR (TempGenJournalLine."Bal. Account Type" = TempGenJournalLine."Bal. Account Type"::Customer) then IF not Customer.GET(TempGenJournalLine."Account No.") then Customer.Get(TempGenJournalLine."Bal. Account No.");
                    SetRange("Customer No.", Customer."No.");
                    if TempGenJournalLine."Applies-to Doc. No." <> '' then AppliedCustomerEntry.SetRange("Document No.", TempGenJournalLine."Applies-to Doc. No.");
                    if TempGenJournalLine."Applies-to ID" <> '' then AppliedCustomerEntry.SetRange("Applies-to ID", TempGenJournalLine."Applies-to ID");
                end;

                trigger OnAfterGetRecord()
                begin
                    GetLineDetails(AppliedCustomerEntry);
                    CurrencySymbol := GLSetup."Local Currency Symbol";
                    if AppliedCustomerEntry."Currency Code" <> '' then
                        if Currency.Get(AppliedCustomerEntry."Currency Code") then
                            CurrencySymbol := Currency.Symbol;
                    if AppliedCustomerEntry."Customer Posting Group" <> '' then
                        if CustPostGroup.Get(AppliedCustomerEntry."Customer Posting Group") then
                            CustGLAccNo := CustPostGroup."Receivables Account";
                    if CustPostGroup."Receivables Account" <> '' then
                        if GLaccount.Get(CustPostGroup."Receivables Account") then
                            CustGLAccName := GLaccount.Name;
                    if FirstLineHasBeenOutput then Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;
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
                column(LineAmount; decLineAmount)
                {
                    AutoFormatExpression = AppliedCustomerEntry."Currency Code";
                    AutoFormatType = 1;
                }
                column(FormatedLineAmount; FormatedLineAmount)
                {
                    AutoFormatExpression = AppliedCustomerEntry."Currency Code";
                    AutoFormatType = 1;
                }
                column(CS; CS)
                {
                }
                column(CustGLAccNo; CustGLAccNo)
                {
                }
                column(CustGLAccName; CustGLAccName)
                {
                }
                column(RemainingAmount; RemainingAmount)
                {
                }
                column(CurrencySymbol; CurrencySymbol)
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
                        Evaluate(RemainingAmount, TempRecordBuffer."Primary Key Field 2 Value");
                        decTotalAmount += decLineAmount;
                    end;
                    FormatedLineAmount := Format(decLineAmount, 0, AutoFormat.ResolveAutoFormat(AutoFormatType::AmountFormat, AppliedCustomerEntry."Currency Code"));
                end;
            }
            dataitem(Total; Integer)
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));

                column(TotalAmount; decTotalAmount)
                {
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
                column(Payment_CurrFactor; Paym_CurrFactor)
                {
                }
                column(Status; optStatus)
                {
                }
                column(SenderName; SenderName)
                {
                }
                column(SenderDate; SenderDate)
                {
                }
                column(ApprovedByCaption; ApproverByCaption)
                {
                }
                column(Approver; ApproverName)
                {
                }
                column(approverDate; ApproverDate)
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
                    FormatedTotalAmount := Format(decTotalAmount, 0, AutoFormat.ResolveAutoFormat(AutoFormatType::AmountFormat, AppliedCustomerEntry."Currency Code"));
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
                LrecGenJnlLine.SetRange("Source Code", SourceCode."Cash Receipt Journal");
                if LrecGenJnlLine.FindSet() then
                    repeat
                        IF ((LrecGenJnlLine."Account Type" = LrecGenJnlLine."Account Type"::Customer) OR (LrecGenJnlLine."Bal. Account Type" = LrecGenJnlLine."Bal. Account Type"::Customer)) AND LrecGenJnlLine.IsApplied() THEN BEGIN
                            clear(TempGenJournalLine);
                            TempGenJournalLine.SetRange("Journal Template Name", LrecGenJnlLine."Journal Template Name");
                            TempGenJournalLine.SetRange("Journal Batch Name", LrecGenJnlLine."Journal Batch Name");
                            //Chang from "Document No." to "Line No."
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
                //Paym_CurrSymbol := GLSetup."LCY Code";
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
                if TempGenJournalLine."Account Type" <> TempGenJournalLine."Account Type"::Customer then begin
                    LrecGenJnlLine.SetRange("Document No.", TempGenJournalLine."Document No.");
                end;
                if LrecGenJnlLine.FindSet() then
                    repeat
                        // Chang From "LrecGenJnlLine" To "TempGenJournalLine" and Remove "+=" to ":="
                        decPaymentAmount := TempGenJournalLine."Amount";
                    //end
                    until LrecGenJnlLine.Next() = 0;
                TempRecordBuffer.DeleteAll();
                GetApprovalStatus(TempGenJournalLine);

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
                            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = const('CASH RECE'));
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
        CompanyAddress := CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City + ' ' + CountryRegion.Name;
        ReportTitle := 'Receive Voucher';
    end;

    var
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        Customer: Record Customer;
        GLentry: Record "G/L Entry";
        GLaccount: Record "G/L Account";
        GLAccNo: Code[20];
        GLAccName: Text[100];
        CustGLAccNo: Code[20];
        CustGLAccName: Text[100];
        BankAccount: Record "Bank Account";
        BankAccPostingGroup: Record "Bank Account Posting Group";
        GLCode: Code[35];
        GLName: Text[50];
        RemainingAmount: Decimal;
        CustPostGroup: Record "Customer Posting Group";
        Currency: Record Currency;
        CountryRegion: Record "Country/Region";
        SourceCode: Record "Source Code Setup";
        salesInvHeader: Record "Sales Invoice Header";
        salesInvLine: Record "Sales Invoice Line";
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

        bolByBatch: Boolean;

        bolByPostingDate: Boolean;

        bolByDocNo: Boolean;
        PrePaymentPercentage: Decimal;
        optStatus: Option Draft,Approved;
        PhoneCaptionLbl: Label 'Phone: ';
        EmailCaptionLbl: Label 'Email: ';
        SenderName: Code[50];
        SenderDate: DateTime;
        ApproverByCaption: Text[50];
        ApproverName: Code[50];
        ApproverDate: DateTime;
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
        CompanyNameKH: Text[250];
        CompanyAddressKH: Text[250];
        AutoFormat: Codeunit "Auto Format";
        AutoFormatType: Enum "Auto Format";
        FormatedRemainingAmount: Text[100];

    local procedure GetLineDetails(parAppliedEntries: Record "Cust. Ledger Entry")
    begin
        PrePaymentPercentage := 1;
        parAppliedEntries.CalcFields("Original Amount");
        if ABS(parAppliedEntries."Amount to Apply") < ABS(parAppliedEntries."Original Amount") then PrePaymentPercentage := ABS(parAppliedEntries."Amount to Apply" / parAppliedEntries."Original Amount");
        case parAppliedEntries."Source Code" of
            SourceCode.Sales:
                begin
                    //Get Line details in Posted Sales Invoice
                    If SalesInvHeader.Get(parAppliedEntries."Document No.") then begin
                        Clear(salesInvLine);
                        SalesInvLine.SetRange("Document No.", SalesInvHeader."No.");
                        if SalesInvLine.FindSet() then
                            repeat
                                if SalesInvLine."No." <> '' then begin
                                    LastLineNo += 1;
                                    TempRecordBuffer.Init();
                                    TempRecordBuffer."Entry No." := LastLineNo;
                                    TempRecordBuffer."Table Name" := SalesInvLine.Description;
                                    TempRecordBuffer."Search Record ID" := SalesInvLine."Document No.";
                                    TempRecordBuffer."Primary Key Field 1 Value" := Format(Round((SalesInvLine."Amount Including VAT" - SalesInvLine."Line Discount Amount" - SalesInvLine."Inv. Discount Amount") * PrePaymentPercentage, 0.01));
                                    // Sum Total Line Amount
                                    salesInvLine.CalcSums("Amount Including VAT");
                                    TempRecordBuffer."Primary Key Field 2 Value" := Format(salesInvLine."Amount Including VAT");
                                    //End
                                    TempRecordBuffer.Insert();
                                end;
                            until SalesInvLine.Next() = 0;
                    end;
                end;
            SourceCode."General Journal":
                begin
                    //Get Line details in Customer Ledger Entry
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
        //SenderDate := 'NO';
        ApproverByCaption := '';
        ApproverName := '';
        //ApproverDate := 'NO';
        GenJnlBatch.Get(parTempGenJnlLine."Journal Template Name", parTempGenJnlLine."Journal Batch Name");
        Clear(ApprovalEntry);
        ApprovalEntry.SetCurrentKey("Table ID", "Document Type", "Document No.", "Sequence No.", "Record ID to Approve");
        ApprovalEntry.SetFilter("Table ID", '%1|%2', DATABASE::"Gen. Journal Batch", DATABASE::"Gen. Journal Line");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1|%2', GenJnlBatch.RecordId, parTempGenJnlLine.RecordId);
        ApprovalEntry.SetRange("Related to Change", false);
        if ApprovalEntry.FindLast() then begin
            if ApprovalEntry.Status = ApprovalEntry.Status::Approved then begin
                optStatus := optStatus::Approved;
                SenderName := ApprovalEntry."Sender ID";
                SenderDate := ApprovalEntry."Date-Time Sent for Approval";
                ApproverByCaption := 'Approved by:';
                ApproverName := ApprovalEntry."Approver ID";
                ApproverDate := ApprovalEntry."Last Date-Time Modified";
            end;
        end;
    end;
}