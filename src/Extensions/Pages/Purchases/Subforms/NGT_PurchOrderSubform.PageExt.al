pageextension 50149 "PurchaseOrderSubform" extends "Purchase Order Subform"
{
    layout
    {
        // Add changes to page layout here
        addlast(Control1)
        {
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                Editable = true;
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Specifies the WHT Business Posting Group is assigned from the Purchase Header Table and is used for all the WHT calculations.';
            }
            field("WHT Product Posting Group"; Rec."WHT Product Posting Group")
            {
                Editable = true;
                ApplicationArea = All;
                ToolTip = 'Specifies the WHT Product Posting Group is assigned from the Product Entity selected in Purchase Line.';
                trigger OnValidate()
                begin
                    UpdateTotalPurchaseQtyAndNumberOfLine(); // Update all totals including WHT
                    CurrPage.Update(); // Refresh the page to show updated totals
                end;
            }
            field("WHT Amount"; Rec."WHT Amount")
            {
                ApplicationArea = All;
                Caption = 'WHT Amount';
                Editable = true;
                trigger OnValidate()
                begin
                    UpdateTotalPurchaseQtyAndNumberOfLine(); // Update all totals including WHT
                    CurrPage.Update(); // Refresh the page to show updated totals
                end;
            }
        }
        addlast(Control37)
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
            }
        }
        addlast(Control43)
        {
            field("TotalAmountExclVAT"; TotalAmountExclVAT)
            {
                Caption = 'Total Amount Excl. WHT';
                CaptionClass = TotalAmountExclWHTCaption;
                ApplicationArea = All;
                Editable = false;
                Style = Strong;
                AutoFormatExpression = Currency.Code;
                AutoFormatType = 1;
            }
        }
        modify(Quantity)
        {
            trigger OnAfterValidate()
            begin
                UpdateTotalPurchaseQtyAndNumberOfLine();
            end;
        }
    }

    var
        TotalAmountDue: Decimal;
        TotalAmountExclVAT: Decimal;
        TotalVATAmount: Decimal;
        TotalWHTAmount: Decimal;
        Currency: Record Currency;
        DocumentTotals: Codeunit "Document Totals";
        TotalWHTCaption: Text[50];
        TotalAmountExclWHTCaption: Text[50];

    trigger OnAfterGetCurrRecord()
    begin
        // Only update totals if we have a valid document and this is not an empty line
        // Avoid triggering during record operations like rename/insert/delete
        if (Rec."Document No." <> '') and (Rec."Line No." > 0) and (not Rec.IsTemporary) then begin
            UpdateTotalPurchaseQtyAndNumberOfLine();
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        // Only update totals if we have a valid document and the record actually has content
        if (Rec."Document No." <> '') and (Rec.Type <> Rec.Type::" ") then
            UpdateTotalPurchaseQtyAndNumberOfLine();
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        // Only update totals if we have a valid document
        if (Rec."Document No." <> '') then
            UpdateTotalPurchaseQtyAndNumberOfLine();
    end;

    procedure UpdateTotalPurchaseQtyAndNumberOfLine();
    var
        PurchaseLine: Record "Purchase Line";
        PurchaseHeader: Record "Purchase Header";
        CurrencyCode: Code[10];
        TotalLineAmount: Decimal;
        TotalWHTDeductible: Decimal;
        TotalWHTNonDeductible: Decimal;
    begin
        // Exit if no document number is assigned yet
        if Rec."Document No." = '' then
            exit;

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