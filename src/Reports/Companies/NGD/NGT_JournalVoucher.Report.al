reportextension 50100 JournalVoucher extends "General Journal - Test"
{

    dataset
    {
        modify("Gen. Journal Batch")
        {
            trigger OnAfterAfterGetRecord()
            var
            begin
                CompanyInfo.SetAutoCalcFields(Picture);
                CompanyInfo.GET();
            end;
        }
        add("Gen. Journal Batch")
        {
            column(CompanyPicture; CompanyInfo.Picture)
            {
            }
            column(CompanyVATRegNo; CompanyInfo."VAT Registration No.")
            {

            }
            column(CompanyAddress; CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City)
            {
            }

            column(CompanyPhone; CompanyInfo."Phone No.")
            {
            }

        }
        add("Gen. Journal Line")
        {
            column(CurrencyCode; "Currency Code")
            {
            }
            column(AccName2; AccName2)
            {
            }
            column(AccountNo; AccountNo)
            {
            }
            column(AccountName; AccountName)
            {
            }
            column(BalAccountType; "Bal. Account Type")
            {
            }
            column(Bal__Account_Type; "Bal. Account Type")
            {
            }
            column(DebitAmount_GenJnlLine; Debit_Amount)
            {
            }
            column(CreditAmount_GenJnlLine; Format((Credit_Amount), 0, '<Precision,2:2><Standard Format,0>'))
            {
            }
            column(BalDebitAmount_GenJnlLine; Format((Credit_Amount), 0, '<Precision,2:2><Standard Format,0>'))
            {
            }
            column(BalCreditAmount_GenJnlLine; Debit_Amount)
            {
            }
            Column(TotalDrAmount; TotalDrAmount)
            {
            }
            Column(TotalCrAmount; TotalCrAmount)
            {
            }
            Column(TotalDebitAmountUSD; FORMAT((TotalDebitAmountUSD), 0, '<Precision,2:2><Standard Format,0>'))
            {
            }
            Column(TotalCreditAmountUSD; FORMAT((TotalCreditAmountUSD), 0, '<Precision,2:2><Standard Format,0>'))
            {
            }
            column(CurrFactor; CurrFactor)
            {
            }
            column(BalAccountName; BalAccountName)
            {
            }
            column(BalAccountName2; BalAccountName2)
            {
            }
            column(BalAccountNo; BalAccountNo)
            {
            }
            column(BalAccountNo2; BalAccountNo2)
            {
            }
            column(CurrCode; CurrCode)
            {
            }
            //column(BalAccNo_GenJnlLine; "Bal. Account No.")
            //{
            //}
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

        }
        modify("Gen. Journal Line")
        {
            trigger OnBeforeAfterGetRecord()
            begin
                AccountNo := "Gen. Journal Line"."Account No.";
            end;

            trigger OnAfterAfterGetRecord()
            var

            begin
                Debit_Amount := 0;
                Credit_Amount := 0;
                IF DocNoCheck <> "Document No." then begin
                    TotalDebitAmount := 0;
                    TotalCreditAmount := 0;
                    TotalBalDebitAmount := 0;
                    TotalBalCreditAmount := 0;
                end;
                TotalDrAmount := 0;
                TotalCrAmount := 0;
                TotalDebitAmountUSD := 0;
                TotalCreditAmountUSD := 0;
                Clear(AccName2);
                Clear(BalAccountName2);
                GLSetup2.Get();
                CurrCode := GLSetup2."LCY Code";

                if "Gen. Journal Line"."Currency Code" <> '' then begin
                    if cCurrency.Get("Gen. Journal Line"."Currency Code") then
                        CurrCode := "Currency Code";
                end;

                CurrFactor := "Currency Factor";
                If "Account No." <> '' then
                    case ("Account Type") of
                        "Account Type"::Customer:
                            begin
                                cust2.get("Account No.");
                                if not cust2.IsEmpty then begin
                                    CustPostGroup.get(Cust2."Customer Posting Group");
                                    if not CustPostGroup.IsEmpty then begin
                                        "Account No." := CustPostGroup."Receivables Account";
                                        if GLAcc2.Get("Account No.") then
                                            AccName2 := GLAcc2.Name;
                                    end;
                                end;
                            end;
                        "Account Type"::Vendor:
                            begin
                                vend2.get("Account No.");
                                if not vend2.IsEmpty then begin
                                    VendPostGroup.get(Vend2."Vendor Posting Group");
                                    if not VendPostGroup.IsEmpty then begin
                                        "Account No." := VendPostGroup."Payables Account";
                                        if GLAcc2.Get("Account No.") then
                                            AccName2 := GLAcc2.Name;
                                    end;
                                end;
                            end;
                        "Account Type"::"Bank Account":
                            begin
                                BankAcc2.get("Account No.");
                                if not BankAcc2.IsEmpty then begin
                                    BankAccPostingGr2.get(BankAcc2."Bank Acc. Posting Group");
                                    if not BankAccPostingGr2.IsEmpty then begin
                                        "Account No." := BankAccPostingGr2."G/L Account No.";
                                        if GLAcc2.Get("Account No.") then
                                            AccName2 := GLAcc2.Name;
                                    end;
                                end;
                            end;
                    end;

                CASE "Bal. Account Type" OF
                    "Bal. Account Type"::Vendor:
                        IF Vendor.GET("Bal. Account No.") THEN BEGIN
                            IF VendPostGroup.GET(Vendor."Vendor Posting Group") THEN BEGIN
                                BalAccountNo2 := VendPostGroup."Payables Account";
                                IF GLAccount.GET(BalAccountNo2) THEN BEGIN
                                    BalAccountName2 := GLAccount.Name;
                                    BalAccountNo2 := GLAccount."No.";
                                END;
                            END;
                        END;
                    "Bal. Account Type"::Customer:
                        IF Customer.GET("Bal. Account No.") THEN BEGIN
                            IF CustPostGroup.GET(Customer."Customer Posting Group") THEN BEGIN
                                BalAccountNo2 := CustPostGroup."Receivables Account";
                                IF GLAccount.GET(BalAccountNo2) THEN BEGIN
                                    BalAccountName2 := GLAccount.Name;
                                    BalAccountNo2 := GLAccount."No.";
                                END;
                            END;
                        END;
                END;

                CASE "Bal. Account Type" OF
                    "Bal. Account Type"::Vendor:
                        IF Vendor.GET("Bal. Account No.") THEN BEGIN
                            BalAccountNo := Vendor."No.";
                            BalAccountName := Vendor.Name;
                        END;

                    "Bal. Account Type"::"G/L Account":
                        IF GLAccount.GET("Bal. Account No.") THEN BEGIN
                            BalAccountNo := GLAccount."No.";
                            BalAccountName := GLAccount.Name;
                        END;

                    "Bal. Account Type"::Customer:
                        IF Customer.GET("Bal. Account No.") THEN BEGIN
                            BalAccountNo := Customer."No.";
                            BalAccountName := Customer.Name;
                        END;
                    "Bal. Account Type"::"Bank Account":
                        IF Customer.GET("Bal. Account No.") THEN BEGIN
                            BalAccountNo := Customer."No.";
                            BalAccountName := Customer.Name;
                        END;
                END;

                Debit_Amount := "Debit Amount";
                Credit_Amount := "Credit Amount";
                IF "Bal. Account No." <> '' then begin
                    BalDebit_Amount := "Credit Amount";
                    BalCredit_Amount := "Debit Amount";
                end;
                TotalDebitAmount += Debit_Amount;
                TotalCreditAmount += Credit_Amount;
                IF "Bal. Account No." <> '' then begin
                    TotalBalDebitAmount += Credit_Amount;
                    TotalBalCreditAmount += Debit_Amount;
                end;
                TotalDrAmount := TotalDebitAmount + TotalBalDebitAmount;
                TotalCrAmount := TotalCreditAmount + TotalBalCreditAmount;

                if "Currency Factor" <> 0 then begin
                    CurrFactor := "Currency Factor";
                    TotalDebitAmountUSD := TotalDrAmount / "Currency Factor";
                    TotalCreditAmountUSD := TotalCrAmount / "Currency Factor";
                end
                else if
                "Currency Factor" = 0 then begin
                    CurrFactor := 1;
                    TotalDebitAmountUSD := TotalDrAmount / 1;
                    TotalCreditAmountUSD := TotalCrAmount / 1;
                end;

                //NGT Approval Cust(-).
                GetApprovalStatus("Gen. Journal Line");
                //NGT Approval Cust(+)
                //NGT cust curr1(+)

                UpdateLineBalance();

                DocNoCheck := "Document No.";

            end;
        }
    }
    rendering
    {
        layout("Journal Voucher")
        {
            Type = RDLC;
            LayoutFile = 'src/Reports/Companies/NGD/Layouts/RDLC/NGT_JournalVoucher.rdlc';
        }
    }

    //Old code
    local procedure GetApprovalStatus(LrecGenJnlLine: Record "Gen. Journal Line")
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
        GenJnlBatch.Get(LrecGenJnlLine."Journal Template Name", LrecGenJnlLine."Journal Batch Name");
        Clear(ApprovalEntry);
        ApprovalEntry.SetCurrentKey("Table ID", "Document Type", "Document No.", "Sequence No.", "Record ID to Approve");
        ApprovalEntry.SetFilter("Table ID", '%1|%2', DATABASE::"Gen. Journal Batch", DATABASE::"Gen. Journal Line");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1|%2', GenJnlBatch.RecordId, LrecGenJnlLine.RecordId);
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

    var
        Vendor: Record Vendor;
        GLAccount: Record "G/L Account";
        Customer: Record Customer;
        BalAccountName: Text[100];
        BalAccountNo: Code[20];
        BalAccountName2: Text[100];
        BalAccName2: Text[100];
        PayableAccountNo: Code[20];
        BalAccountNo2: Code[20];
        Cust2: Record Customer;
        vend2: Record Vendor;
        AccName2: Text;
        AccountNo: Text;
        AccountName: Text;
        GLAcc2: record "G/L Account";
        BankAcc2: Record "Bank Account";
        VendPostGroup: Record "Vendor Posting Group";
        CustPostGroup: Record "Customer Posting Group";
        BankAccPostingGr2: Record "Bank Account Posting Group";
        Debit_Amount: Decimal;
        Credit_Amount: Decimal;
        BalDebit_Amount: Decimal;
        BalCredit_Amount: Decimal;
        TotalDebitAmount: Decimal;
        TotalCreditAmount: Decimal;
        TotalBalDebitAmount: Decimal;
        TotalBalCreditAmount: Decimal;
        TotalDrAmount: Decimal;
        TotalCrAmount: Decimal;
        TotalDebitAmountUSD: Decimal;
        TotalCreditAmountUSD: Decimal;
        CurrFactor: Decimal;
        SenderName: Code[50];
        SenderDate: DateTime;
        ApproverByCaption: Text[50];
        ApproverName: Code[50];
        ApproverDate: DateTime;
        optStatus: Option Draft,Approved;
        CompanyInfo: Record "Company Information";
        CurrCode: Code[10];
        GLSetup2: Record "General Ledger Setup";
        cCurrency: Record Currency;
        DocNoCheck: Code[20];

}
