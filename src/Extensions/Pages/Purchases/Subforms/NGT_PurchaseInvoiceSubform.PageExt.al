pageextension 50144 "NGT_PurchaseInvoiceSubform" extends "Purch. Invoice Subform"
{
    layout
    {
        // Add changes to page layout here
        addlast(PurchDetailLine)
        {
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                Editable = TRUE;
                Caption = 'WHT Business Posting Group';
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Specifies the WHT Product Posting Group is assigned from the Product Entity selected in Purchase Line.';
            }
            field("WHT Product Posting Group"; Rec."WHT Product Posting Group")
            {
                Editable = true;
                Caption = 'WHT Product Posting Group';
                ApplicationArea = All;
                ToolTip = 'Specifies the sum of the value in the Total WHT Amount Excl. all taxes field on all lines in the document';
            }
            field("WHT Amount"; Rec."WHT Amount")
            {
                Editable = true;
                Caption = 'WHT Amount';
                ApplicationArea = All;
                ToolTip = 'Specifies the sum of the value in the Total WHT Amount Excl. all taxes field on all lines in the document';
                trigger OnValidate()
                begin
                    UpdateTotalWHT();
                end;
            }
        }
        addlast(Control15)
        {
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
        addlast(Control33)
        {
            field(TotalWHTAmount; TotalWHTAmount)
            {
                Caption = 'Total WHT';
                CaptionClass = TotalWHTCaption;
                ApplicationArea = All;
                Editable = false;
                AutoFormatExpression = Currency.Code;
                AutoFormatType = 1;
                Style = Strong;
                StyleExpr = true;
            }
        }
        modify(Quantity)
        {
            trigger OnAfterValidate()
            begin
                UpdateTotalWHT();
            end;
        }
    }
    var
        TotalAmountExclVAT: Decimal;
        TotalVATAmount: Decimal;
        WHTAmount: Decimal;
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
        // Only update totals if we have a valid document and the record actually has content
        if (Rec."Document No." <> '') and (Rec.Type <> Rec.Type::" ") then
            UpdateTotalWHT();
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        // Only update totals if we have a valid document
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
        PurchaseLine: Record "Purchase Line";
        PurchaseHeader: Record "Purchase Header";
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

        // Get currency from purchase header
        if PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then begin
            CurrencyCode := PurchaseHeader."Currency Code";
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
        PurchaseLine.Reset();
        PurchaseLine.CopyFilters(Rec);
        if PurchaseLine.FindSet() then begin
            repeat
                // Add line amount to total
                TotalLineAmount += PurchaseLine."Line Amount";

                // Categorize WHT amounts by type (deductible vs non-deductible)
                if PurchaseLine."WHT Amount" <> 0 then begin
                    if StrPos(PurchaseLine."WHT Product Posting Group", '(D)') > 0 then begin
                        // Deductible WHT: reduces total amount
                        TotalWHTDeductible += PurchaseLine."WHT Amount";
                    end else if StrPos(PurchaseLine."WHT Product Posting Group", '(ND)') > 0 then begin
                        // Non-deductible WHT: does not reduce total amount
                        TotalWHTNonDeductible += PurchaseLine."WHT Amount";
                    end;
                end;
            until PurchaseLine.Next() = 0;
        end;

        // Calculate final totals
        TotalWHTAmount := TotalWHTDeductible + TotalWHTNonDeductible;

        // Calculate Total Amount Excl. WHT based on WHT logic:
        // - For deductible WHT: Total Amount - WHT Amount
        // - For non-deductible WHT: Total Amount (no deduction)
        TotalAmountExclVAT := TotalLineAmount - TotalWHTDeductible;
    end;

}