codeunit 50149 "NGT_WHTEvents"
{
    SingleInstance = true;

    // === Event Subscribers for Purchase Line Changes ===
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'WHT Product Posting Group', false, false)]
    local procedure OnAfterValidate_WHTProductPostingGroup(var Rec: Record "Purchase Line"; xRec: Record "Purchase Line")
    begin
        if Rec."WHT Product Posting Group" <> xRec."WHT Product Posting Group" then
            RecalculateWHT(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Quantity', false, false)]
    local procedure OnAfterValidate_Quantity(var Rec: Record "Purchase Line"; xRec: Record "Purchase Line")
    begin
        if (Rec.Quantity <> xRec.Quantity) and (Rec."WHT Product Posting Group" <> '') then
            RecalculateWHT(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Amount', false, false)]
    local procedure OnAfterValidate_Amount(var Rec: Record "Purchase Line"; xRec: Record "Purchase Line")
    begin
        if (Rec.Amount <> xRec.Amount) and (Rec."WHT Product Posting Group" <> '') then
            RecalculateWHT(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Direct Unit Cost', false, false)]
    local procedure OnAfterValidate_DirectUnitCost(var Rec: Record "Purchase Line"; xRec: Record "Purchase Line")
    begin
        if (Rec."Direct Unit Cost" <> xRec."Direct Unit Cost") and (Rec."WHT Product Posting Group" <> '') then
            RecalculateWHT(Rec);
    end;

    local procedure RecalculateWHT(var Rec: Record "Purchase Line")
    var
        PurchHeader: Record "Purchase Header";
    begin
        if Rec."WHT Product Posting Group" = '' then begin
            Rec."WHT Amount" := 0;
            exit;
        end;
        if Rec."WHT Product Posting Group" = 'NONE' then begin
            Rec."WHT Amount" := 0;
            exit;
        end;
        // Recalculate WHT Amount based on the current line data
        Rec.Validate("WHT Amount", CalculateWHTAmount(Rec));
    end;

    local procedure CalculateWHTAmount(PurchLine: Record "Purchase Line"): Decimal
    var
        WHTPostingSetup: Record "WHT Posting Setup";
        WHTRate: Decimal;
    begin
        WHTPostingSetup.SetLoadFields("WHT Product Posting Group", "WHT %");
        WHTPostingSetup.SetRange("WHT Product Posting Group", PurchLine."WHT Product Posting Group");

        if not WHTPostingSetup.FindFirst() then begin
            exit(0);
        end;

        if not (StrPos(PurchLine."WHT Product Posting Group", '(D)') > 0) and
           not (StrPos(PurchLine."WHT Product Posting Group", '(ND)') > 0) then
            Error('Invalid WHT Product Posting Group format. Expected (D) or (ND).');

        WHTRate := WHTPostingSetup."WHT %";
        exit(Round(PurchLine.Amount * WHTRate / 100));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'WHT Amount', true, true)]
    local procedure OnValidate_WHTAmount(var Rec: Record "Purchase Line")
    var
        PurchaseHeader: Record "Purchase Header";
        ConfirmQst: Label 'WHT Amount is changed to %1. Do you want to change VAT Bus. Posting Group to NON VAT?';
    begin
        if (Rec."WHT Amount" <> 0) then begin
            PurchaseHeader.Get(Rec."Document Type", Rec."Document No.");
            if PurchaseHeader."VAT Bus. Posting Group" <> 'NON VAT' then
                Message(ConfirmQst, Rec."WHT Amount");
        end;
    end;

    // Move the existing CheckWHTLines to trigger on document validation instead
    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterInsertEvent', '', true, true)]
    local procedure OnValidateDocument(var Rec: Record "Purchase Header")
    begin
        CheckWHTLines(Rec);
    end;

    local procedure CheckWHTLines(var Rec: Record "Purchase Header")
    var
        PurchLine: Record "Purchase Line";
        HasWHTLines: Boolean;
        ConfirmQst: Label 'One or more lines have WHT Amount. Do you want to change their VAT Bus. Posting Group to NON VAT?';
    begin
        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."No.");
        if PurchLine.FindSet() then
            repeat
                if PurchLine."WHT Amount" <> 0 then
                    HasWHTLines := true;
            until (PurchLine.Next() = 0) or HasWHTLines;

        if HasWHTLines then
            if Confirm(ConfirmQst) then
                UpdateVATPostingGroup(Rec);
    end;

    local procedure UpdateVATPostingGroup(PurchHeader: Record "Purchase Header")
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.SetRange("Document Type", PurchHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchHeader."No.");
        if PurchLine.FindSet() then
            repeat
                if PurchLine."WHT Amount" <> 0 then begin
                    PurchLine.Validate("VAT Bus. Posting Group", 'NON VAT');
                    PurchLine.Modify(true);
                end;
            until PurchLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePostPurchaseDoc', '', true, true)]
    local procedure OnBeforePostPurchaseDoc(var PurchaseHeader: Record "Purchase Header")
    var
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        LineNo: Integer;
    begin
        // Store WHT data before posting for later use
        StoreWHTData(PurchaseHeader);

        // For preview mode, post WHT entries immediately with original document number
        // Create separate WHT entries for each purchase line with WHT
        PostWHTEntriesForEachLine(PurchaseHeader, true, LineNo, '', GenJnlPostLine);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPostPurchaseDoc', '', true, true)]
    local procedure OnAfterPostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; PurchRcpHdrNo: Code[20]; RetShptHdrNo: Code[20]; PurchInvHdrNo: Code[20]; PurchCrMemoHdrNo: Code[20]; CommitIsSupressed: Boolean)
    var
        PostedDocNo: Code[20];
        LineNo: Integer;
        IsPreview: Boolean;
    begin
        // Exit if no WHT amounts to process
        if (GlobalWHTDeductible = 0) and (GlobalWHTNonDeductible = 0) then
            exit;

        // Determine the correct posted document number based on document type
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Order,
            PurchaseHeader."Document Type"::Invoice:
                begin
                    PostedDocNo := PurchInvHdrNo;
                    IsPreview := (PurchInvHdrNo = '');
                end;
            PurchaseHeader."Document Type"::"Return Order",
            PurchaseHeader."Document Type"::"Credit Memo":
                begin
                    PostedDocNo := PurchCrMemoHdrNo;
                    IsPreview := (PurchCrMemoHdrNo = '');
                end;
            else
                exit; // Unknown document type
        end;

        // For preview mode, exit since WHT entries are already posted in OnBeforePostPurchaseDoc
        if IsPreview then
            exit;

        // Only proceed if we have a valid posted document number (actual posting mode)
        if PostedDocNo = '' then
            exit;

        // Post separate WHT entries for each purchase line with WHT
        LineNo := 0;
        PostWHTEntriesForEachLine(PurchaseHeader, false, LineNo, PostedDocNo, GenJnlPostLine);
    end;

    /// <summary>
    /// Posts separate WHT entries for each purchase line that has WHT Amount
    /// This ensures each line type (Item vs G/L Account) gets its own WHT entry with specific description
    /// </summary>
    local procedure PostWHTEntriesForEachLine(PurchaseHeader: Record "Purchase Header"; IsPreview: Boolean; var LineNo: Integer; PostedDocNo: Code[20]; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        PurchLine: Record "Purchase Line";
        PostedPurchInvLine: Record "Purch. Inv. Line";
        IsDeductible: Boolean;
        GLAccountNo: Code[20];
        Description: Text[100];
    begin
        if IsPreview then begin
            // For preview mode, iterate through purchase lines
            PurchLine.SetRange("Document Type", PurchaseHeader."Document Type");
            PurchLine.SetRange("Document No.", PurchaseHeader."No.");
            if PurchLine.FindSet() then
                repeat
                    if PurchLine."WHT Amount" <> 0 then begin
                        // Determine if this is deductible or non-deductible WHT
                        IsDeductible := StrPos(PurchLine."WHT Product Posting Group", '(D)') > 0;

                        // Get G/L Account from WHT Posting Setup
                        GLAccountNo := GetWHTAccountFromSetup(PurchLine."WHT Product Posting Group");

                        // Pass the specific line description 
                        Description := PurchLine.Description;

                        // Post WHT entry for this specific line
                        PostWHTEntry(PurchaseHeader, PurchLine."WHT Amount", GLAccountNo, Description, IsDeductible, true, LineNo, '', GenJnlPostLine, PurchLine."WHT Product Posting Group", PurchLine);
                    end;
                until PurchLine.Next() = 0;
        end else begin
            // For actual posting, iterate through posted purchase invoice lines
            PostedPurchInvLine.SetRange("Document No.", PostedDocNo);
            if PostedPurchInvLine.FindSet() then
                repeat
                    if PostedPurchInvLine."WHT Amount" <> 0 then begin
                        // Determine if this is deductible or non-deductible WHT
                        IsDeductible := StrPos(PostedPurchInvLine."WHT Product Posting Groups", '(D)') > 0;

                        // Get G/L Account from WHT Posting Setup
                        GLAccountNo := GetWHTAccountFromSetup(PostedPurchInvLine."WHT Product Posting Groups");

                        // Pass the specific line description
                        Description := PostedPurchInvLine.Description;

                        // Post WHT entry for this specific line  
                        PostWHTEntry(PurchaseHeader, PostedPurchInvLine."WHT Amount", GLAccountNo, Description, IsDeductible, false, LineNo, PostedDocNo, GenJnlPostLine, PostedPurchInvLine."WHT Product Posting Groups", PostedPurchInvLine);
                    end;
                until PostedPurchInvLine.Next() = 0;
        end;
    end;

    // Global variables to store WHT data
    var
        GlobalWHTDeductible: Decimal;
        GlobalWHTNonDeductible: Decimal;
        GlobalVendorNo: Code[20];
        GlobalDeductibleWHTGroup: Code[20];     // Store specific WHT Product Posting Group from line
        GlobalNonDeductibleWHTGroup: Code[20];  // Store specific WHT Product Posting Group from line

    local procedure StoreWHTData(PurchaseHeader: Record "Purchase Header")
    var
        PurchLine: Record "Purchase Line";
    begin
        // Reset global variables
        GlobalWHTDeductible := 0;
        GlobalWHTNonDeductible := 0;
        GlobalVendorNo := PurchaseHeader."Buy-from Vendor No.";
        GlobalDeductibleWHTGroup := '';
        GlobalNonDeductibleWHTGroup := '';

        // Calculate total WHT amounts and store the WHT Product Posting Groups from lines
        PurchLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchaseHeader."No.");

        if PurchLine.FindSet() then
            repeat
                if PurchLine."WHT Amount" <> 0 then begin
                    if StrPos(PurchLine."WHT Product Posting Group", '(D)') > 0 then begin
                        GlobalWHTDeductible += PurchLine."WHT Amount";
                        // Store the specific WHT Product Posting Group from this line (e.g., "SERVICE-R(D)")
                        if GlobalDeductibleWHTGroup = '' then
                            GlobalDeductibleWHTGroup := PurchLine."WHT Product Posting Group";
                    end else if StrPos(PurchLine."WHT Product Posting Group", '(ND)') > 0 then begin
                        GlobalWHTNonDeductible += PurchLine."WHT Amount";
                        // Store the specific WHT Product Posting Group from this line (e.g., "RENTAL-NR (ND)")
                        if GlobalNonDeductibleWHTGroup = '' then
                            GlobalNonDeductibleWHTGroup := PurchLine."WHT Product Posting Group";
                    end;
                end;
            until PurchLine.Next() = 0;
    end;

    /// <summary>
    /// Gets G/L Account from WHT Posting Setup using specific WHT Product Posting Group from purchase line
    /// Example: Line has "SERVICE-R(D)" -> Gets Prepaid WHT Account Code from setup for "SERVICE-R(D)"
    ///          Line has "RENTAL-NR (ND)" -> Gets Payable WHT Account Code from setup for "RENTAL-NR (ND)"
    /// </summary>
    local procedure GetWHTAccountFromSetup(WHTProductPostingGroup: Code[20]): Code[20]
    var
        WHTPostingSetup: Record "WHT Posting Setup";
    begin
        // Find the setup record using the specific WHT Product Posting Group from purchase line
        WHTPostingSetup.SetLoadFields("WHT Product Posting Group", "Payable WHT Account Code");
        WHTPostingSetup.SetRange("WHT Product Posting Group", WHTProductPostingGroup);
        if not WHTPostingSetup.FindFirst() then
            Error('No WHT Posting Setup found for Product Posting Group %1', WHTProductPostingGroup);

        // Return the appropriate G/L Account based on the type (D) or (ND)
        if StrPos(WHTProductPostingGroup, '(D)') > 0 then
            exit(WHTPostingSetup."Payable WHT Account Code")   // For deductible types like "SERVICE-R(D)" 
        else
            exit(WHTPostingSetup."Payable WHT Account Code");  // For non-deductible types like "RENTAL-NR (ND)"
    end;

    /// <summary>
    /// Gets Expense Account from WHT Posting Setup for non-deductible WHT entries
    /// This replaces hardcoded account numbers with configurable accounts from setup
    /// </summary>
    local procedure GetExpenseAccountFromSetup(WHTProductPostingGroup: Code[20]): Code[20]
    var
        WHTPostingSetup: Record "WHT Posting Setup";
    begin
        // Find the setup record using the specific WHT Product Posting Group from purchase line
        WHTPostingSetup.SetLoadFields("WHT Product Posting Group", "Prepaid WHT Account Code");
        WHTPostingSetup.SetRange("WHT Product Posting Group", WHTProductPostingGroup);
        if not WHTPostingSetup.FindFirst() then
            Error('No WHT Posting Setup found for Product Posting Group %1', WHTProductPostingGroup);

        // For now, use Prepaid WHT Account Code as the expense account
        // This can be changed to a dedicated expense account field if available in your setup
        exit(WHTPostingSetup."Prepaid WHT Account Code");
    end;

    /// <summary>
    /// Posts WHT (Withholding Tax) entries to the general journal for both deductible and non-deductible WHT types.
    /// This procedure handles the creation of journal lines for WHT calculations during purchase document posting.
    /// </summary>
    /// <param name="PurchaseHeader">The purchase header record containing document information</param>
    /// <param name="WHTAmount">The calculated WHT amount to be posted</param>
    /// <param name="GLAccountNo">The G/L account number for WHT posting (from WHT Posting Setup)</param>
    /// <param name="Description">Description for the journal line entry</param>
    /// <param name="ReduceVendorBalance">Boolean flag indicating if this WHT entry should reduce vendor balance (true for deductible WHT)</param>
    /// <param name="IsPreview">Boolean flag indicating if this is a posting preview mode</param>
    /// <param name="LineNo">Line number for journal entry (incremented for preview mode)</param>
    /// <param name="PostedDocNo">Posted document number (used for actual posting mode)</param>
    /// <param name="GenJnlPostLine">General journal posting line codeunit for processing the entry</param>
    local procedure PostWHTEntry(PurchaseHeader: Record "Purchase Header"; WHTAmount: Decimal; GLAccountNo: Code[20]; Description: Text[100]; ReduceVendorBalance: Boolean; IsPreview: Boolean; var LineNo: Integer; PostedDocNo: Code[20]; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; SpecificWHTGroup: Code[20]; SourceLine: Variant)
    var
        GenJnlLine: Record "Gen. Journal Line";
        ExpenseAccount: Code[20];
        PurchLine: Record "Purchase Line";
        PostedPurchInvLine: Record "Purch. Inv. Line";
        DocumentNo: Code[20];
        WHTAmountLCY: Decimal;
        WHTPostingSetup: Record "WHT Posting Setup";
        WHTRate: Decimal;
        FormattedDescription: Text[100];
        GLAccount: Record "G/L Account";
        ExpenseDescription: Text[100];
    begin
        // Convert WHT amount to LCY with proper rounding precision
        if PurchaseHeader."Currency Code" <> '' then begin
            // For foreign currency documents, convert WHT amount to LCY using currency factor
            if PurchaseHeader."Currency Factor" <> 0 then
                WHTAmountLCY := Round(WHTAmount / PurchaseHeader."Currency Factor", 0.01)
            else
                WHTAmountLCY := WHTAmount;
        end else begin
            // For LCY documents, use the amount as-is
            WHTAmountLCY := WHTAmount;
        end;

        // Get WHT rate from posting setup for description formatting using specific WHT group
        WHTRate := 0;
        if SpecificWHTGroup <> '' then begin
            WHTPostingSetup.SetRange("WHT Product Posting Group", SpecificWHTGroup);
            if WHTPostingSetup.FindFirst() then
                WHTRate := WHTPostingSetup."WHT %";
        end;

        // Use the description passed in (from the specific purchase line)
        ExpenseDescription := Description;

        // Format description as: When (D): Deduct - WHT + Rate + Description from purchase line
        // When (ND): Non-Deduct - WHT + Rate + Description from purchase line
        if StrPos(SpecificWHTGroup, '(ND)') > 0 then
            FormattedDescription := StrSubstNo('Non-Deduct - WHT %1% %2', Format(WHTRate, 0, '<Integer>'), ExpenseDescription)
        else
            FormattedDescription := StrSubstNo('WHT %1% %2', Format(WHTRate, 0, '<Integer>'), ExpenseDescription);
        // Determine document number based on mode
        if IsPreview then begin
            DocumentNo := PurchaseHeader."No.";
            LineNo += 10000;
        end else
            DocumentNo := PostedDocNo;

        // Create WHT entry 
        Clear(GenJnlLine);
        GenJnlLine.Init();
        GenJnlLine."Journal Template Name" := 'GENERAL';
        GenJnlLine."Journal Batch Name" := 'DEFAULT';

        if IsPreview then
            GenJnlLine."Line No." := LineNo
        else
            GenJnlLine."Line No." := GetNextLineNo();

        GenJnlLine."Posting Date" := PurchaseHeader."Posting Date";
        GenJnlLine."Document No." := DocumentNo;
        GenJnlLine."Document Date" := PurchaseHeader."Document Date";
        GenJnlLine.Description := FormattedDescription;

        // WHT entries should use base currency (LCY) for proper accounting
        GenJnlLine."Currency Code" := '';
        GenJnlLine."Currency Factor" := 0;
        GenJnlLine."System-Created Entry" := true;

        // Create WHT entry (same structure for both deductible and non-deductible)
        if ReduceVendorBalance then begin
            // DEDUCTIBLE WHT: Create entry that reduces vendor balance (payment shows net amount)
            GenJnlLine."Account Type" := GenJnlLine."Account Type"::Vendor;
            GenJnlLine."Account No." := GlobalVendorNo;
            GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"G/L Account";
            GenJnlLine."Bal. Account No." := GLAccountNo;

            case PurchaseHeader."Document Type" of
                PurchaseHeader."Document Type"::Order,
                PurchaseHeader."Document Type"::Invoice:
                    begin
                        GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
                        GenJnlLine.Amount := WHTAmountLCY;
                        GenJnlLine.Validate(Amount);
                    end;
                PurchaseHeader."Document Type"::"Credit Memo",
                PurchaseHeader."Document Type"::"Return Order":
                    begin
                        GenJnlLine."Document Type" := GenJnlLine."Document Type"::Refund;
                        GenJnlLine.Amount := WHTAmountLCY;
                        GenJnlLine.Validate(Amount);
                    end;
                else begin
                    GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;
                    GenJnlLine.Amount := WHTAmountLCY;
                    GenJnlLine.Validate(Amount);
                end;
            end;

            // Only apply to document in actual posting, not in preview
            if not IsPreview then begin
                GenJnlLine."Applies-to Doc. Type" := GenJnlLine."Applies-to Doc. Type"::Invoice;
                GenJnlLine."Applies-to Doc. No." := PostedDocNo;
            end;

            // Validate and post the WHT entry
            GenJnlLine.Validate("Account No.");
            GenJnlLine.Validate("Bal. Account No.");
            GenJnlLine.Validate(Amount);
            GenJnlPostLine.RunWithCheck(GenJnlLine);
        end else begin
            // NON-DEDUCTIBLE WHT: Create two separate G/L entries in LCY

            // Get the expense account from WHT Posting Setup
            ExpenseAccount := GetExpenseAccountFromSetup(SpecificWHTGroup);

            GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";

            // Determine the correct G/L account from the source line
            if IsPreview then begin
                // For preview, use the purchase line information
                if SourceLine.IsRecord then begin
                    PurchLine := SourceLine;
                    if PurchLine.Type = PurchLine.Type::Item then begin
                        GenJnlLine."Account No." := '12004';  // Inventory account for items
                    end
                    else if PurchLine.Type = PurchLine.Type::"G/L Account" then begin
                        GenJnlLine."Account No." := PurchLine."No.";  // Use the specific G/L account from the line
                    end
                    else begin
                        GenJnlLine."Account No." := '12004';  // Default fallback
                    end;
                end else begin
                    GenJnlLine."Account No." := '12004';  // Default fallback
                end;
            end else begin
                // For actual posting, use the posted line information
                if SourceLine.IsRecord then begin
                    PostedPurchInvLine := SourceLine;
                    if PostedPurchInvLine.Type = PostedPurchInvLine.Type::Item then begin
                        GenJnlLine."Account No." := '12004';  // Inventory account for items
                    end
                    else if PostedPurchInvLine.Type = PostedPurchInvLine.Type::"G/L Account" then begin
                        GenJnlLine."Account No." := PostedPurchInvLine."No.";  // Use the specific G/L account from the line
                    end
                    else begin
                        GenJnlLine."Account No." := '12004';  // Default fallback
                    end;
                end else begin
                    GenJnlLine."Account No." := '12004';  // Default fallback
                end;
            end;

            if IsPreview then begin
                // For preview mode, show both entries per line to give complete view

                // First entry: Debit to Inventory/G/L Account
                GenJnlLine."Account Type" := GenJnlLine."Account Type"::"G/L Account";
                GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"G/L Account";
                GenJnlLine."Bal. Account No." := '';  // No bal account for preview
                GenJnlLine."Document Type" := GenJnlLine."Document Type"::" ";
                GenJnlLine.Amount := WHTAmountLCY;  // Positive amount (debit)
                GenJnlLine.Validate("Account No.");
                GenJnlLine.Validate(Amount);
                GenJnlPostLine.RunWithCheck(GenJnlLine);

                // Second entry: Credit to WHT Payable Account
                LineNo += 10000;
                GenJnlLine."Line No." := LineNo;
                GenJnlLine."Account No." := GLAccountNo;
                GenJnlLine.Amount := -WHTAmountLCY;  // Negative amount (credit)
                GenJnlLine.Validate("Account No.");
                GenJnlLine.Validate(Amount);
                GenJnlPostLine.RunWithCheck(GenJnlLine);
            end else begin
                // For actual posting, create two separate balanced entries

                // First entry: Debit to Inventory/G/L Account, Credit to WHT Payable
                GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"G/L Account";
                GenJnlLine."Bal. Account No." := GLAccountNo;  // WHT Payable Account
                GenJnlLine."Document Type" := GenJnlLine."Document Type"::" ";
                GenJnlLine.Amount := WHTAmountLCY;  // Positive = Debit to Inventory/GL, Credit to WHT Payable
                GenJnlLine.Validate("Account No.");
                GenJnlLine.Validate("Bal. Account No.");
                GenJnlLine.Validate(Amount);
                GenJnlPostLine.RunWithCheck(GenJnlLine);

                // No second entry needed - the balanced entry above handles both accounts
            end;
        end;
    end;

    local procedure GetNextLineNo(): Integer
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        GenJnlLine.SetRange("Journal Template Name", 'GENERAL');
        GenJnlLine.SetRange("Journal Batch Name", 'DEFAULT');
        if GenJnlLine.FindLast() then
            exit(GenJnlLine."Line No." + 10000)
        else
            exit(10000);
    end;
}