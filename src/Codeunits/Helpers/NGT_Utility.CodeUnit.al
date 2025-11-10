//Cloud logic Clone
codeunit 50142 Utility
{
    var
        GLSetup: Record "General Ledger Setup";
        MinPostingThreshold: Decimal;
    // Procedure to process Sales Orders
    procedure ProcessGLPosting(var SalesHeader: Record "Sales Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; GenJnlLineDocNo: Code[20]; GenLedSetup: Record "General Ledger Setup")
    var
        SalesLine: Record "Sales Line";
        Item: Record Item;
        Customer: Record Customer;
        PLTPostingSetup: Record "PLT Posting Setup";
        PTOIPostingSetup: Record "Profit Tax Setup";
        FOCAmount: Decimal;
        TotalAmountInclPLTExclVAT: Decimal;
    begin
        if GenLedSetup."Enable Profit Tax" then
            ProcessPTOI(SalesHeader, GenJnlPostLine, GenJnlLineDocNo, SalesLine, Item, Customer, PTOIPostingSetup);
        if GenLedSetup."Enable PLT" then
            ProcessPLT(SalesHeader, GenJnlPostLine, GenJnlLineDocNo, SalesLine, Item, Customer, PLTPostingSetup, FOCAmount, TotalAmountInclPLTExclVAT);
    end;

    // Common procedure to handle PTOI (Profit Tax on Invoice)
    procedure ProcessPTOI(
       var SalesHeader: Record "Sales Header";
       var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
       GenJnlLineDocNo: Code[20];
       var SalesLine: Record "Sales Line";
       var Item: Record Item;
       var Customer: Record Customer;
       var PTOIPostingSetup: Record "Profit Tax Setup")
    var
        DebitGenJnlLine: Record "Gen. Journal Line";
        CreditGenJnlLine: Record "Gen. Journal Line";
        FOCAmount: Decimal;
    begin
        // Calculate the FOC Amount
        FOCAmount := CalculateFOCAmount(SalesHeader, SalesLine, Item, Customer, true);
        // Get the Profit Tax Setup
        PTOIPostingSetup.Get(PTOIPostingSetup."PROFIT TAX");

        // Initialize and post the Debit General Journal Line
        InitializeGenJnlLine(DebitGenJnlLine, SalesHeader, GenJnlLineDocNo, PTOIPostingSetup."Payable Profit Tax Account", FOCAmount, true, SalesLine, PTOIPostingSetup);
        GenJnlPostLine.RunWithCheck(DebitGenJnlLine);

        // Initialize and post the Credit General Journal Line
        InitializeGenJnlLine(CreditGenJnlLine, SalesHeader, GenJnlLineDocNo, PTOIPostingSetup."Expense Profit Tax Account", FOCAmount, false, SalesLine, PTOIPostingSetup);
        GenJnlPostLine.RunWithCheck(CreditGenJnlLine);
    end;

    // Common procedure to handle PLT (Public Light Tax)
    procedure ProcessPLT(var SalesHeader: Record "Sales Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; GenJnlLineDocNo: Code[20]; var SalesLine: Record "Sales Line"; var Item: Record Item; var Customer: Record Customer; var PLTPostingSetup: Record "PLT Posting Setup"; var FOCAmount: Decimal; var TotalAmountInclPLTExclVAT: Decimal)
    var
        PayablePLTGenJnlLine: Record "Gen. Journal Line";
        ExpensePLTGenJnlLine: Record "Gen. Journal Line";
        AmountInclPLTExclVAT: Decimal;
    begin
        //FOCAmount := CalculateFOCAmount(SalesHeader, SalesLine, Item, Customer, false); //In Case by total PLT

        if SalesLine.FindSet() then
            repeat
                if SalesLine.Type = SalesLine.Type::Item then begin
                    Item.Get(SalesLine."No.");
                    if Item."PLT Product Posting Group" <> '' then begin
                        PLTPostingSetup.Get(Item."PLT Product Posting Group");
                        AmountInclPLTExclVAT := CalculatePLTAmountByLine(SalesLine, FOCAmount, PLTPostingSetup, SalesHeader); //GL Posting PLT By Line

                        InitializePLTGenJnlLines(PayablePLTGenJnlLine, ExpensePLTGenJnlLine, SalesHeader, GenJnlLineDocNo, SalesLine, PLTPostingSetup, AmountInclPLTExclVAT);

                        GenJnlPostLine.RunWithCheck(PayablePLTGenJnlLine);
                        GenJnlPostLine.RunWithCheck(ExpensePLTGenJnlLine);

                        TotalAmountInclPLTExclVAT += AmountInclPLTExclVAT;
                    end;
                end;
            until SalesLine.Next() = 0;
    end;

    // Helper function to initialize General Journal Lines
    procedure InitializeGenJnlLine(
       var GenJnlLine: Record "Gen. Journal Line";
       var SalesHeader: Record "Sales Header";
       GenJnlLineDocNo: Code[20];
       AccountNo: Code[20];
       FOCAmount: Decimal;
       IsDebit: Boolean;
       var SalesLine: Record "Sales Line";
       var PTOIPostingSetup: Record "Profit Tax Setup")
    begin
        // Initialize the General Journal Line
        GenJnlLine.Init();
        GenJnlLine."Document Type" := GetDocumentType(SalesHeader."Document Type");
        GenJnlLine."Document No." := GenJnlLineDocNo;
        GenJnlLine."Posting Date" := SalesHeader."Posting Date";
        GenJnlLine."Document Date" := SalesHeader."Document Date";
        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
        GenJnlLine."Account No." := AccountNo;
        GenJnlLine."Shortcut Dimension 1 Code" := SalesLine."Shortcut Dimension 1 Code";
        GenJnlLine."Shortcut Dimension 2 Code" := SalesLine."Shortcut Dimension 2 Code";

        // Validate currency-related fields
        GenJnlLine.Validate("Currency Code", SalesHeader."Currency Code");
        GenJnlLine.Validate("Currency Factor", SalesHeader."Currency Factor");

        // Set Description
        GenJnlLine.Description := 'PTOI ' + Format(Abs(PTOIPostingSetup.ProfitTaxRate)) + '% for ' + Format(SalesHeader."No.");

        // Calculate and validate the Amount
        SalesLine.CalcSums("Amount");
        GenJnlLine.Validate(Amount, CalculatePTOIAmount(SalesHeader, SalesLine."Amount", FOCAmount, IsDebit));
    end;

    // Helper function to initialize PLT Journal Lines
    procedure InitializePLTGenJnlLines(var PayableGenJnlLine: Record "Gen. Journal Line"; var ExpenseGenJnlLine: Record "Gen. Journal Line"; var SalesHeader: Record "Sales Header"; GenJnlLineDocNo: Code[20]; var SalesLine: Record "Sales Line"; var PLTPostingSetup: Record "PLT Posting Setup"; AmountInclPLTExclVAT: Decimal)
    begin
        InitializePLTGenJnlLine(PayableGenJnlLine, SalesHeader, GenJnlLineDocNo, PLTPostingSetup."Payable PLT Account Code", SalesLine, AmountInclPLTExclVAT, true);
        InitializePLTGenJnlLine(ExpenseGenJnlLine, SalesHeader, GenJnlLineDocNo, PLTPostingSetup."PLT Expense Account Code", SalesLine, AmountInclPLTExclVAT, false);
    end;

    // Helper function to get Document Type
    procedure GetDocumentType(DocumentType: Enum "Sales Document Type"): Enum "Gen. Journal Document Type"
    begin
        case DocumentType of
            DocumentType::Order, DocumentType::Invoice:
                exit(Enum::"Gen. Journal Document Type"::Invoice);
            DocumentType::"Return Order", DocumentType::"Credit Memo":
                exit(Enum::"Gen. Journal Document Type"::"Credit Memo");
        end;
    end;

    // Helper function to initialize PLT Journal Line
    procedure InitializePLTGenJnlLine(var GenJnlLine: Record "Gen. Journal Line"; var SalesHeader: Record "Sales Header"; GenJnlLineDocNo: Code[20]; AccountNo: Code[20]; var SalesLine: Record "Sales Line"; AmountInclPLTExclVAT: Decimal; IsPayable: Boolean)
    begin
        //Message('2.SalesHeader."Document Type = %1', SalesHeader."Document Type");
        GenJnlLine.Init();
        GenJnlLine."Document Type" := GetDocumentType(SalesHeader."Document Type");
        GenJnlLine."Document No." := GenJnlLineDocNo;
        GenJnlLine."Posting Date" := SalesHeader."Posting Date";
        GenJnlLine."Document Date" := SalesHeader."Document Date";
        GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
        GenJnlLine."Account No." := AccountNo;
        GenJnlLine.Description := 'PLT Amount for ' + Format(SalesHeader."No.") + ' ' + Format(SalesLine.Description);
        GenJnlLine."Shortcut Dimension 1 Code" := SalesLine."Shortcut Dimension 1 Code";
        GenJnlLine."Shortcut Dimension 2 Code" := SalesLine."Shortcut Dimension 2 Code";
        GenJnlLine.Amount := AmountInclPLTExclVAT;
        if SalesHeader."Document Type" in [SalesHeader."Document Type"::"Return Order", SalesHeader."Document Type"::"Credit Memo"] then begin
            begin
                if not IsPayable then
                    GenJnlLine.Amount := -GenJnlLine.Amount;
            end;
        end
        else
            if IsPayable then
                GenJnlLine.Amount := -GenJnlLine.Amount;

        GenJnlLine.Validate(Amount, GenJnlLine.Amount);
    end;


    // Helper function to calculate FOC Amount
    procedure CalculateFOCAmount(var SalesHeader: Record "Sales Header"; var SalesLine: Record "Sales Line"; var Item: Record Item; var Customer: Record Customer; IsPTOI: boolean): Decimal
    var
        FOCAmount: Decimal;
        UnitPriceExclVAT: Decimal;
        Currency: Record Currency;
    begin
        Customer.Get(SalesHeader."Bill-to Customer No.");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");

        if SalesLine.FindSet() then
            repeat
                if SalesLine.Type = SalesLine.Type::Item then begin
                    Item.Get(SalesLine."No.");
                    if SalesHeader."FOCCustomer" then
                        if IsPTOI then begin
                            FOCAmount += SalesLine."FIFO Unit Cost" * SalesLine.Quantity;
                        end
                        else begin
                            //apply only for PLT Item
                            if (Item."PLT Product Posting Group" <> '') then begin
                                //Using Unit Price Instead of FIFO Unit Cost for PLT 
                                UnitPriceExclVAT := (SalesLine."Unit Price" / (1 + (SalesLine."VAT %" / 100)));
                                if SalesHeader."Prices Including VAT" then begin
                                    FOCAmount += round(UnitPriceExclVAT * SalesLine.Quantity, 0.01, '=');
                                end
                                else begin
                                    FOCAmount += Round(SalesLine."Unit Price" * SalesLine.Quantity, 0.01, '=');
                                end;
                            end

                        end;


                end;
            until SalesLine.Next() = 0;
        exit(FOCAmount);
    end;

    procedure CalculatePLTAmountByLine(
       var SalesLine: Record "Sales Line";
       FOCAmount: Decimal;
       var PLTPostingSetup: Record "PLT Posting Setup";
       var SalesHeader: Record "Sales Header"
       ): Decimal
    var
        AmountInclPLTExclVAT: Decimal;
        UnitPriceExclVAT: Decimal;
        PLITPostingAmount: Decimal;
    begin
        UnitPriceExclVAT := (SalesLine."Unit Price" / (1 + (SalesLine."VAT %" / 100)));
        PLITPostingAMount := round(UnitPriceExclVAT * SalesLine.Quantity, 0.001, '=');

        if SalesHeader.FOCCustomer then begin
            AmountInclPLTExclVAT := Abs((Abs(PLITPostingAmount)) / PLTPostingSetup."PLT line Amount %");
        end
        else
            AmountInclPLTExclVAT := Abs((Abs(SalesLine.Amount)) / PLTPostingSetup."PLT line Amount %");

        AmountInclPLTExclVAT := Abs(AmountInclPLTExclVAT * (PLTPostingSetup."PLT Base Rate" / 100));
        AmountInclPLTExclVAT := Abs(AmountInclPLTExclVAT * (PLTPostingSetup."PLT %" / 100));
        exit(Round(AmountInclPLTExclVAT));
    end;
    // Helper function to calculate PLT Amount
    procedure CalculatePLTAmount(
        var SalesLine: Record "Sales Line";
        FOCAmount: Decimal;
        var PLTPostingSetup: Record "PLT Posting Setup";
        var SalesHeader: Record "Sales Header"
        ): Decimal
    var
        AmountInclPLTExclVAT: Decimal;
    begin
        if SalesHeader.FOCCustomer then begin
            AmountInclPLTExclVAT := Abs((Abs(FOCAmount)) / PLTPostingSetup."PLT line Amount %");
        end
        else
            AmountInclPLTExclVAT := Abs((Abs(SalesLine.Amount)) / PLTPostingSetup."PLT line Amount %");

        AmountInclPLTExclVAT := Abs(AmountInclPLTExclVAT * (PLTPostingSetup."PLT Base Rate" / 100));
        AmountInclPLTExclVAT := Abs(AmountInclPLTExclVAT * (PLTPostingSetup."PLT %" / 100));
        exit(Round(AmountInclPLTExclVAT));
    end;
    // Helper function to calculate PTOI Amount
    procedure CalculatePTOIAmount(var SalesHeader: Record "Sales Header"; var PostingAmount: Decimal; FOCAmount: Decimal; IsDebit: Boolean): Decimal
    var
        PTOIPostingSetup: Record "Profit Tax Setup";
        GLSetup: Record "General Ledger Setup";
        Amount: Decimal;
    begin
        PTOIPostingSetup.Get(PTOIPostingSetup."PROFIT TAX")
        ;
        GLSetup.Get();

        if GLSetup."Allow Small Amount Posting" then begin
            if SalesHeader.FOCCustomer then
                Amount := Round(Abs(FOCAmount) * (PTOIPostingSetup.ProfitTaxRate / 100), 0.00001, '=')
            else
                Amount := Round(Abs(PostingAmount) * (PTOIPostingSetup.ProfitTaxRate / 100), 0.00001, '=');

            // If greater than 0 but below rounding precision, adjust up
            if (Amount > 0) and (Amount < GLSetup."Amount Rounding Precision") then
                Amount := GLSetup."Amount Rounding Precision";
        end else begin
            if SalesHeader.FOCCustomer then
                Amount := Round(Abs(FOCAmount) * (PTOIPostingSetup.ProfitTaxRate / 100))
            else
                Amount := Round(Abs(PostingAmount) * (PTOIPostingSetup.ProfitTaxRate / 100));
        end;

        //Message('1.SalesHeader."Document Type = %1', SalesHeader."Document Type");
        if SalesHeader."Document Type" in [SalesHeader."Document Type"::"Return Order", SalesHeader."Document Type"::"Credit Memo"] then begin
            if not IsDebit then
                Amount := -Amount;
        end
        else begin
            if IsDebit then
                Amount := -Amount;
        end;

        exit(Amount);
    end;

    procedure GetBankAccount(BankAccountNo: Code[20]; var BankAccPostingGroup: Record "Bank Account Posting Group"): Boolean
    var
        BankAccount: Record "Bank Account";
    begin
        // Try to get the Bank Account record
        if not BankAccount.Get(BankAccountNo) then
            exit(false); // Return false if the Bank Account is not found

        // Try to get the Bank Account Posting Group record
        if not BankAccPostingGroup.Get(BankAccount."Bank Acc. Posting Group") then
            exit(false); // Return false if the Posting Group is not found

        // Return true if both records are found
        exit(true);
    end;
}