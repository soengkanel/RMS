pageextension 50148 "PostedPurchInvSubform" extends "Posted Purch. Invoice Subform"
{
    layout
    {
        addlast(Control1)
        {
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                Editable = false;
                Caption = 'WHT Business Posting Group';
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Specifies the WHT Product Posting Group is assigned from the Product Entity selected in Purchase Line.';
            }
            field("WHT Product Posting Groups"; Rec."WHT Product Posting Groups")
            {
                Editable = false;
                Caption = 'WHT Product Posting Group';
                ApplicationArea = All;
                ToolTip = 'Specifies the sum of the value in the Total WHT Amount Excl. all taxes field on all lines in the document';
            }
            field("WHT Amount"; Rec."WHT Amount")
            {
                Editable = false;
                Caption = 'WHT Amount';
                ApplicationArea = All;
            }
        }
        addlast(Control7)
        {
            field("TotalWHTAmount"; TotalWHTAmount)
            {
                ApplicationArea = All;
                Caption = 'Total WHT';
                CaptionClass = TotalWHTCaption;
                Editable = false;
                AutoFormatExpression = Currency.Code;
                AutoFormatType = 1;
                Style = Strong;
                StyleExpr = true;
            }
            field("TotalAmountExclVAT"; TotalAmountExclVAT)
            {
                Caption = 'Total Amount Excl. WHT';
                CaptionClass = TotalAmountExclWHTCaption;
                ApplicationArea = All;
                Editable = false;
                AutoFormatExpression = Currency.Code;
                AutoFormatType = 1;
                Style = Strong;
                StyleExpr = true;
            }
        }
    }
    var
        TotalAmountExclVAT: Decimal;
        TotalVATAmount: Decimal;
        Currency: Record Currency;
        DocumentTotals: Codeunit "Document Totals";

    trigger OnAfterGetCurrRecord()
    begin
        // Only update totals if we have a valid document and this is not an empty line
        if (Rec."Document No." <> '') and (Rec."Line No." > 0) then
            UpdateTotalWHT();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        // Posted records shouldn't be inserted, but add safeguard just in case
        if (Rec."Document No." <> '') and (Rec.Type <> Rec.Type::" ") then
            UpdateTotalWHT();
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        // Posted records shouldn't be deleted, but add safeguard just in case
        if (Rec."Document No." <> '') then
            UpdateTotalWHT();
    end;

    var
        TotalWHTAmount: Decimal;
        TotalPurchaseQuantity: Decimal;
        NumberOfLine: Integer;
        TotalWHTCaption: Text[50];
        TotalAmountExclWHTCaption: Text[50];

    procedure UpdateTotalWHT();
    var
        PurchInvLine: Record "Purch. Inv. Line";
        PurchInvHeader: Record "Purch. Inv. Header";
        CurrencyCode: Code[10];
        TotalLineAmount: Decimal;
        TotalWHTDeductible: Decimal;
        TotalWHTNonDeductible: Decimal;
    begin
        TotalWHTAmount := 0;
        TotalAmountExclVAT := 0;
        TotalLineAmount := 0;
        TotalWHTDeductible := 0;
        TotalWHTNonDeductible := 0;

        // Get currency from posted purchase invoice header
        if PurchInvHeader.Get(Rec."Document No.") then begin
            CurrencyCode := PurchInvHeader."Currency Code";
            if CurrencyCode = '' then begin
                Currency.InitRoundingPrecision();
                CurrencyCode := 'USD'; // Default local currency
            end else begin
                Currency.Get(CurrencyCode);
                Currency.TestField("Amount Rounding Precision");
            end;
        end else
            CurrencyCode := 'USD';

        // Update captions with currency suffix
        TotalWHTCaption := 'Total WHT (' + CurrencyCode + ')';
        TotalAmountExclWHTCaption := 'Total Amount Excl. WHT (' + CurrencyCode + ')';

        // Calculate totals by processing each line individually
        PurchInvLine.Reset();
        PurchInvLine.CopyFilters(Rec);
        if PurchInvLine.FindSet() then begin
            repeat
                // Add line amount to total
                TotalLineAmount += PurchInvLine."Line Amount";

                // Categorize WHT amounts by type (deductible vs non-deductible)
                if PurchInvLine."WHT Amount" <> 0 then begin
                    if StrPos(PurchInvLine."WHT Product Posting Groups", '(D)') > 0 then begin
                        // Deductible WHT: reduces total amount
                        TotalWHTDeductible += PurchInvLine."WHT Amount";
                    end else if StrPos(PurchInvLine."WHT Product Posting Groups", '(ND)') > 0 then begin
                        // Non-deductible WHT: does not reduce total amount
                        TotalWHTNonDeductible += PurchInvLine."WHT Amount";
                    end;
                end;
            until PurchInvLine.Next() = 0;
        end;

        // Calculate final totals
        TotalWHTAmount := TotalWHTDeductible + TotalWHTNonDeductible;

        // Calculate Total Amount Excl. WHT based on WHT logic:
        // - For deductible WHT: Total Amount - WHT Amount
        // - For non-deductible WHT: Total Amount (no deduction)
        TotalAmountExclVAT := TotalLineAmount - TotalWHTDeductible;
    end;
}