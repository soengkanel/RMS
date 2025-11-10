pageextension 50197 "NGT_PurchaseCrMemoSubform" extends "Purch. Cr. Memo Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter("Shortcut Dimension 2 Code")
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
        }
        /*
                addlast(Control15)
                {
                    field("Total WHT"; WHTAmount)
                    {
                        ApplicationArea = All;
                        Caption = 'Total WHT';
                        Editable = false;
                        AutoFormatExpression = Currency.Code;
                        AutoFormatType = 1;
                        CaptionClass = DocumentTotals.GetTotalVATCaption(Currency.Code);
                        ToolTip = 'Specifies the sum of the value in the Total WHT Amount Excl. all taxes field on all lines in the document';
                    }
                }
            }

            actions
            {
            }
            var
                WHTAmount: Decimal;
                Currency: Record Currency;
                DocumentTotals: Codeunit "Document Totals";

            procedure UpdateTotalWHTAmount()
            var
                purchLine: Record "Purchase Line";
                IsHandled: Boolean;
                DocumentTotals: Codeunit "Document Totals";

            begin
                IsHandled := false;
                WHTAmount := 0;
                purchLine.Reset();
                purchLine.Copyfilters(rec);
                //purchLine.CalcSums()
                //WHTAmount := purchLine.
            end;
            */
    }
}