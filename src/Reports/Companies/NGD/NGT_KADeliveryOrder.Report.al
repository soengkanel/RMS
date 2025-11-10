report 50167 "NGT_KADeliveryOrder"
{
    DefaultLayout = Word;
    WordLayout = 'src/Reports/Companies/NGD/Layouts/Words/NGT_KADeliveryOrder.docx';
    Caption = 'Delivery Order';
    UsageCategory = None;
    PdfFontEmbedding = Yes;
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(SalesShipmentHeader; "Sales Shipment Header")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Sell-to Customer No.", "No. Printed";
            RequestFilterHeading = 'Sales Shipment Header';

            column(CompanyPicture; DummyCompanyInfo.Picture)
            {
            }
            column(CompanyNameKH; CompanyInfo.NameKH)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyAddressKH; CompanyInfo.AddressKH)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyEmail; CompanyInfo."E-Mail")
            {
            }
            column(CompanyTelephone; CompanyInfo."Phone No.")
            {
            }
            column(CompanyVATTIN; CompanyInfo."VAT Registration No.")
            {
            }
            column(CompanyBankName; CompanyInfo."Bank Name")
            {
            }
            column(CompanyBankAccNo; CompanyInfo."Bank Account No.")
            {
            }
            column(CustomerShipToName; SalesShipmentHeader."Ship-to Name")
            {
            }
            column(CustomerName; Customer.Name)
            {
            }
            column(CustomerAddress; CustomerAddress)
            {
            }
            column(CustomerEmail; Customer."E-Mail")
            {
            }
            column(CustomerTelephone; Customer."Phone No.")
            {
            }
            column(CustomerVATTIN; Customer."VAT Registration No.")
            {
            }
            column(SellToCustomerNo_SalesShipHdr; SalesShipmentHeader."Sell-to Customer No.")
            {
            }
            column(DocumentDate_SalesShipHdr; Format(SalesShipmentHeader."Document Date", 0, 4))
            {
            }
            column(ShipmentNo_SalesShipHdr; SalesShipmentHeader."No.")
            {
            }
            column(PostingDate_SalesShipHdr; Format(SalesShipmentHeader."Posting Date", 0, 4))
            {
            }
            column(ExternalDocNo_SalesShipHdr; SalesShipmentHeader."External Document No.")
            {
            }
            column(OrderNo_SalesShipHdr; SalesShipmentHeader."Order No.")
            {
            }
            dataitem(SalesShipmentLine; "Sales Shipment Line")
            {
                DataItemLink = "Document No." = FIELD("No.");
                DataItemLinkReference = SalesShipmentHeader;
                DataItemTableView = SORTING("Document No.", "Line No.");

                column(LineNo; LineNo)
                {
                }
                column(Line_Barcode; codBarcode)
                {
                }
                column(Line_SKUNo; codCustSKU)
                {
                }
                column(Line_ItemNo; SalesShipmentLine."No.")
                {
                }
                column(Line_Description; SalesShipmentLine.Description)
                {
                }
                column(Line_UOM; txtUOM)
                {
                }
                column(Line_Qty; decConvertedQty)
                {
                }
                trigger OnPreDataItem()
                begin
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;
                    LineNo := 0;
                end;

                trigger OnAfterGetRecord()
                var
                    LrecBarcodeCrossRef: Record "Item Reference";
                    LrecCustSKUCrossRef: Record "Item Reference";
                begin
                    if FirstLineHasBeenOutput then Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;
                    LineNo += 1;
                    codBarcode := '';
                    codCustSKU := '';
                    LrecBarcodeCrossRef.SetRange("Item No.", SalesShipmentLine."No.");
                    LrecBarcodeCrossRef.SetRange("Reference Type", LrecBarcodeCrossRef."Reference Type"::"Bar Code");
                    if LrecBarcodeCrossRef.FindFirst() then codBarcode := LrecBarcodeCrossRef."Reference No.";
                    LrecCustSKUCrossRef.SetRange("Item No.", SalesShipmentLine."No.");
                    LrecCustSKUCrossRef.SetRange("Reference Type", LrecCustSKUCrossRef."Reference Type"::Customer);
                    LrecCustSKUCrossRef.SetRange("Reference Type No.", SalesShipmentLine."Sell-to Customer No.");
                    if LrecCustSKUCrossRef.FindFirst() then codCustSKU := LrecCustSKUCrossRef."Reference No.";
                    If SalesShipmentLine.Type = SalesShipmentLine.Type::Item then txtUOM := 'PK';
                    GetConvertedQty(SalesShipmentLine.Quantity, decConvertedQty, SalesShipmentLine);
                    decTotalQty += decConvertedQty;
                end;
            }
            dataitem(Total; Integer)
            {
                DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1));

                column(TotalQty; decTotalQty)
                {
                }
            }
            trigger OnPreDataItem()
            begin
                FirstLineHasBeenOutput := false;
                decTotalQty := 0;
            end;

            trigger OnAfterGetRecord()
            begin
                Customer.Get(SalesShipmentHeader."Sell-to Customer No.");
                IF CountryRegion.Get(Customer."Country/Region Code") then;
                CustomerAddress := Customer.Address + ' ' + Customer.City + CountryRegion.Name;
            end;

            trigger OnPostDataItem()
            begin
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
    trigger OnInitReport()
    begin
        GLSetup.Get();
        CompanyInfo.SetAutoCalcFields(Picture);
        CompanyInfo.Get();
        IF CountryRegion.Get(CompanyInfo."Country/Region Code") then;
        CompanyAddress := CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City + ' ' + CountryRegion.Name;
    end;

    trigger OnPreReport()
    begin
    end;

    trigger OnPostReport()
    begin
    end;

    var
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        GLSetup: Record "General Ledger Setup";
        CountryRegion: Record "Country/Region";
        Customer: Record Customer;
        FirstLineHasBeenOutput: Boolean;
        CompanyAddress: Text[250];
        CustomerAddress: Text[250];
        LineNo: Integer;
        codBarcode: code[20];
        codCustSKU: Code[20];
        txtUOM: Text;
        decConvertedQty: Decimal;
        decTotalQty: Decimal;

    local procedure GetConvertedQty(pQty: Decimal; var pConvertedQty: Decimal; SalesShipLine: Record "Sales Shipment Line")
    var
        LrecSalesShipmentLine: Record "Sales Shipment Line";
        LrecItemUnitOfMeasure: Record "Item Unit of Measure";
    begin
        GLSetup.Get();
        pConvertedQty := 0;
        //Check line if has different UOM
        Clear(LrecSalesShipmentLine);
        LrecSalesShipmentLine.SetRange("Document No.", SalesShipLine."Document No.");
        LrecSalesShipmentLine.SetRange("Line No.", SalesShipmentLine."Line No.");
        LrecSalesShipmentLine.SetRange(Type, LrecSalesShipmentLine.Type::Item);
        if LrecSalesShipmentLine.FindFirst() then pConvertedQty += (LrecSalesShipmentLine.Quantity * LrecSalesShipmentLine."Qty. per Unit of Measure");
        if pConvertedQty <> Round(pConvertedQty, 1) then pConvertedQty := Round(pConvertedQty, GLSetup."Amount Rounding Precision");
    end;
}
