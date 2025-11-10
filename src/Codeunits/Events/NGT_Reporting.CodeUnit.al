codeunit 62357 "NGT_CustomReporting"
{
    [EventSubscriber(ObjectType::Report, Report::NGT_SalesInvoice, 'OnBeforeLineOnAfterGetRecord', '', false, false)]
    local procedure OnBeforeLineOnAfterGetRecordSI(var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesInvoiceLine: Record "Sales Invoice Line")
    begin
        CalculateLineAmounts(SalesInvoiceHeader.FOCCustomer, SalesInvoiceHeader."Prices Including VAT",
                             SalesInvoiceLine."FIFO Unit Cost", SalesInvoiceLine."VAT %",
                             SalesInvoiceLine."Amount", SalesInvoiceLine."Unit Price", SalesInvoiceLine."Line Amount");
    end;

    [EventSubscriber(ObjectType::Report, Report::NGC_NonTaxSalesCreditMemo, 'OnBeforeLineOnAfterGetRecord', '', false, false)]
    local procedure OnBeforeLineOnAfterGetRecordNonSCM(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var SalesCrMemoLine: Record "Sales Cr.Memo Line")
    begin
        CalculateLineAmounts(SalesCrMemoHeader.FOCCustomer, SalesCrMemoHeader."Prices Including VAT",
                             SalesCrMemoLine."FIFO Unit Cost", SalesCrMemoLine."VAT %",
                             SalesCrMemoLine."Amount", SalesCrMemoLine."Unit Price", SalesCrMemoLine."Line Amount");
    end;

    [EventSubscriber(ObjectType::Report, Report::NGT_TaxSalesCreditMemo, 'OnBeforeLineOnAfterGetRecord', '', false, false)]
    local procedure OnBeforeLineOnAfterGetRecordTaxSCM(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var SalesCrMemoLine: Record "Sales Cr.Memo Line")
    begin
        CalculateLineAmounts(SalesCrMemoHeader.FOCCustomer, SalesCrMemoHeader."Prices Including VAT",
                             SalesCrMemoLine."FIFO Unit Cost", SalesCrMemoLine."VAT %",
                             SalesCrMemoLine."Amount", SalesCrMemoLine."Unit Price", SalesCrMemoLine."Line Amount");
    end;

    local procedure CalculateLineAmounts(FOCCustomer: Boolean; PricesIncludingVAT: Boolean; FIFOUnitCost: Decimal; VATPercent: Decimal; Amount: Decimal; var UnitPrice: Decimal; var LineAmount: Decimal)
    var
        LineVATAmount: Decimal;
        AmountVAT: Decimal;
    begin
        LineVATAmount := 0;
        AmountVAT := 0;

        if FOCCustomer then begin
            if PricesIncludingVAT then begin
                LineVATAmount := Round(FIFOUnitCost * VATPercent / 100, 0.01);
                AmountVAT := Amount * Round(VATPercent / 100, 0.01);
            end;
            UnitPrice := Round(FIFOUnitCost + LineVATAmount, 0.01);
            LineAmount := Round(LineAmount, 0.01);
        end
        else begin
            UnitPrice := Round(UnitPrice, 0.01);
            LineAmount := Round(LineAmount, 0.01);
        end;
    end;
}
