report 50150 "NGT_TaxSalesCreditMemo"
{
    WordLayout = 'src/Reports/Companies/NGD/Layouts/Words/NGT_TaxSalesCreditMemo.docx';
    //RDLCLayout = 'src/Reports/Layouts/RDLC/NGT_TaxSalesCreditMemo.rdlc';

    DefaultLayout = Word;
    Caption = 'Sales - Credit Memo';
    PreviewMode = PrintLayout;
    WordMergeDataItem = Header;

    dataset
    {
        dataitem(Header; "Sales Cr.Memo Header")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Sell-to Customer No.", "No. Printed";
            RequestFilterHeading = 'Posted Sales Credit Memo';

            //Bonna
            column(CompanyNameKH; CompanyInfo.NameKH)
            {
            }
            column(CompanyBankAccountNoKHR; CompanyInfo.CompanyBankAccountNoKHR)
            {
            }
            column(CompanyBankName; CompanyInfo."Bank Name")
            {
            }
            column(CompanyBankName_Lbl; CompanyInfoBankNameLbl)
            {
            }
            column(CompanyBankBranchNo; CompanyInfo."Bank Branch No.")
            {
            }
            column(CompanyBankBranchNo_Lbl; CompanyInfo.FieldCaption("Bank Branch No."))
            {
            }
            column(CompanyBankAccountNo; CompanyInfo."Bank Account No.")
            {
            }
            column(CompanyBankAccountNo_Lbl; CompanyInfoBankAccNoLbl)
            {
            }
            column(CompanyAddr; CompanyInfo.Address)
            {
            }
            column(CompanyAddressKH; CompanyInfo.AddressKH)
            {
            }
            column(CompanyVATRegNo; CompanyInfo.GetVATRegistrationNumber)
            {
            }
            column(CompanyVATRegNo_Lbl; CompanyInfo.GetVATRegistrationNumberLbl)
            {
            }
            column(CompanySWIFT; CompanyInfo."SWIFT Code")
            {
            }
            column(CompanySWIFT_Lbl; CompanyInfo.FieldCaption("SWIFT Code"))
            {
            }
            //End
            column(CompanyPicture; DummyCompanyInfo.Picture)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyEMail; CompanyInfo."E-Mail")
            {
            }
            column(CompanyPhoneNo; PhoneCaptionLbl + CompanyInfo."Phone No.")
            {
            }
            // column(CompanyPhoneNo_Lbl; CompanyInfoPhoneNoLbl)
            // {
            // }           
            column(CustomerNameKH; Cust."NameKH")
            {
            }
            column(CustomerName; CustomerName)
            {
            }
            column(CustomerAddressKH; Cust."AddressKH")
            {
            }
            // column(CustomerAddressKH; Cust."Address 2")
            // {
            // }
            column(CustomerAddress; Cust.Address)
            {
            }
            column(CustomerCity; Cust.City)
            {
            }
            column(CustomerVATTIN; CustomerVATRegNo)
            {
            }
            column(CustomerPhone; CustomerPhoneNo)
            {
            }
            column(CreditMemoNo; Header."No.")
            {
            }
            column(PostingDate; Format(Header."Posting Date", 0, 4))
            {
            }
            column(ShipToName; ShipToName)
            {
            }
            column(POReference; Header."Your Reference")
            {
            }
            dataitem(Line; "Sales Cr.Memo Line")
            {
                DataItemLink = "Document No." = FIELD("No.");
                DataItemLinkReference = Header;
                DataItemTableView = SORTING("Document No.", "Line No.");

                column(lineSequenceNumber; lineSequenceNumber)
                {
                }
                column(ItemNo_Line; "No.")
                {
                }
                column(Barcode_Line; codBarcode)
                {
                }
                column(CustomerSKU_Line; codCustSKU)
                {
                }
                column(Description_Line; Description)
                {
                }
                column(Description_2; "Description 2")
                {

                }
                column(Quantity_Line; Format(Line.Quantity))
                {
                }
                column(UnitOfMeasure; "Unit of Measure")
                {
                }
                column(UnitPrice; ROUND(Line."Unit Price", 0.01))
                {
                }
                column(LineAmount_Line; ROUND("Line Amount", 0.01))
                {
                }
                trigger OnAfterGetRecord()
                var
                    LrecBarcodeCrossRef: Record "Item Reference";
                    LrecCustSKUCrossRef: Record "Item Reference";
                    LrecGLEntry: Record "G/L Entry";
                    LrecPLTSetup: Record "PLT Posting Setup";
                    LrecItem: Record Item;
                begin
                    if Line."No." = '' then CurrReport.Skip();
                    if FirstLineHasBeenOutput then Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;
                    totalQuantity += Quantity;
                    lineSequenceNumber += 1;
                    codBarcode := '';
                    codCustSKU := '';
                    //Barcode
                    LrecBarcodeCrossRef.SetRange("Item No.", Line."No.");
                    LrecBarcodeCrossRef.SetRange("Reference Type", LrecBarcodeCrossRef."Reference Type"::"Bar Code");
                    if LrecBarcodeCrossRef.FindFirst() then codBarcode := LrecBarcodeCrossRef."Reference No.";
                    //Customer SKU
                    LrecCustSKUCrossRef.SetRange("Item No.", Line."No.");
                    LrecCustSKUCrossRef.SetRange("Reference Type", LrecCustSKUCrossRef."Reference Type"::Customer);
                    LrecCustSKUCrossRef.SetRange("Reference Type No.", Line."Sell-to Customer No.");
                    if LrecCustSKUCrossRef.FindFirst() then codCustSKU := LrecCustSKUCrossRef."Reference No.";
                    OnBeforeLineOnAfterGetRecord(Header, Line);
                    //Get PLT Amount
                    if Line.Type = Line.Type::Item then
                        if LrecItem.Get(Line."No.") then
                            if LrecPLTSetup.Get(LrecItem."PLT Product Posting Group") then begin
                                Clear(LrecGLEntry);
                                LrecGLEntry.SetRange("Document No.", Line."Document No.");
                                LrecGLEntry.SetRange("Posting Date", Line."Posting Date");
                                LrecGLEntry.SetRange("G/L Account No.", LrecPLTSetup."PLT Expense Account Code");
                                if (LrecGLEntry.FindSet()) and (cCalcuatePlt = false) then begin
                                    repeat

                                        PLTAmount += ABS(LrecGLEntry.Amount);
                                    until LrecGLEntry.Next() <= 0;
                                    cCalcuatePlt := true;
                                End;
                                /*
                                if LrecGLEntry.Count > 1 then begin
                                    LrecGLEntry.SetRange(PLTProductPostingGrp, LrecPLTSetup."PLT Product Posting Group");
                                    if LrecGLEntry.FindFirst() then PLTAmount += ABS(LrecGLEntry.Amount);
                                end
                                else //OLD PLT version
                                    if LrecGLEntry.FindFirst() then PLTAmount := ABS(LrecGLEntry.Amount);
                                */
                            end;
                    //(+)Cust
                    TotalSubTotal += "Line Amount";
                    TotalAmountVAT += "Amount Including VAT" - Amount;
                    TotalAmountInclVAT += "Amount Including VAT";
                end;

                trigger OnPreDataItem()
                begin
                    lineSequenceNumber := 0;
                    totalQuantity := 0;
                    PLTAmount := 0;
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;
                end;
            }
            dataitem(Totals; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));

                column(totalQuantity; FORMAT(totalQuantity))
                {
                }
                column(SubTotal; Round(TotalSubTotal, 0.01))
                {
                    AutoFormatExpression = Header."Currency Code";
                    AutoFormatType = 1;
                }
                column(PLTAmount; Round(PLTAmount, 0.01))
                {
                }
                column(PLTVAT; Round(TotalAmountVAT, 0.01))
                {
                }
                column(TotalWithVAT; Round(TotalAmountInclVAT, 0.01))
                {
                }
                column(ExchangeRateAsText; ExchangeRateText)
                {
                }
                column(CalculatedExchangeAmount; Format(Round((TotalAmountInclVAT * CustomExchangeRate), 1)))
                {
                }
                trigger OnPreDataItem()
                begin
                end;
            }
            trigger OnAfterGetRecord()
            var
                CurrencyExchangeRate: Record "Currency Exchange Rate";
                PaymentServiceSetup: Record "Payment Service Setup";
                //O365SalesInvoiceMgmt: Codeunit "O365 Sales Invoice Mgmt";
                LrecCustomer: Record Customer;
                LrecSalesInvHeader: Record "Sales Invoice Header";
            begin
                if "Language Code" <> '' then begin
                    "Language Code" := Lang.GetUserLanguageCode;
                    CurrReport.Language := Lang.GetLanguageIdOrDefault("Language Code");
                end;
                CalcFields("Work Description");
                if SellToContact.Get("Sell-to Contact No.") then;
                if BillToContact.Get("Bill-to Contact No.") then;
                if not Cust.Get("Bill-to Customer No.") then Clear(Cust);
                CurrencyExchangeRate.FindCurrency("Posting Date", 'KHR', 1);
                ExchangeRateText := Format(ROUND(CurrencyExchangeRate."Exchange Rate Amount", 0.01));
                CustomExchangeRate := CurrencyExchangeRate."Exchange Rate Amount";
                CalcFields("Amount Including VAT");
                TotalSubTotal := 0;
                TotalAmountVAT := 0;
                TotalAmountInclVAT := 0;
                // Customer Info
                LrecCustomer.get("Sell-to Customer No.");
                CustomerName := "Sell-to Customer Name";
                if CustomerName = '' then CustomerName := LrecCustomer.Name;
                CustomerVATRegNo := "VAT Registration No.";
                if CustomerVATRegNo = '' then CustomerVATRegNo := LrecCustomer."VAT Registration No.";
                CustomerPhoneNo := "Sell-to Phone No.";
                if CustomerPhoneNo = '' then CustomerPhoneNo := LrecCustomer."Phone No.";
                ShipToName := Header."Bill-to Name";
                if (Header."Applies-to Doc. Type" = Header."Applies-to Doc. Type"::Invoice) AND (Header."Applies-to Doc. No." <> '') then begin
                    if LrecSalesInvHeader.Get(Header."Applies-to Doc. No.") then ShipToName := LrecSalesInvHeader."Ship-to Name";
                end;
            end;

            trigger OnPreDataItem()
            begin
                FirstLineHasBeenOutput := false;
            end;
        }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
        }
        actions
        {
        }
    }
    labels
    {
    }
    trigger OnInitReport()
    begin
        GLSetup.Get();
        CompanyInfo.SetAutoCalcFields(Picture);
        CompanyInfo.Get();
        SalesSetup.Get();
        IF CountryRegion.Get(CompanyInfo."Country/Region Code") then;
        CompanyAddress := CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City + ' ' + CountryRegion.Name;
    end;

    var
        //Bonna
        CompanyInfoBankAccNoLbl: Label 'Account No.';
        CompanyInfoBankNameLbl: Label 'Bank';
        //End
        GLSetup: Record "General Ledger Setup";
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        SalesSetup: Record "Sales & Receivables Setup";
        Cust: Record Customer;
        CountryRegion: Record "Country/Region";
        CompanyAddress: Text[250];
        CustomerName: Text[100];
        CustomerAddress: Text[250];
        CustomerVATRegNo: Text[20];
        CustomerPhoneNo: Text[30];
        SellToContact: Record Contact;
        BillToContact: Record Contact;
        Lang: Codeunit Language;
        TotalSubTotal: Decimal;
        TotalAmountInclVAT: Decimal;
        TotalAmountVAT: Decimal;
        FirstLineHasBeenOutput: Boolean;
        ExchangeRateText: Text;
        lineSequenceNumber: Integer;
        totalQuantity: Decimal;
        CustomExchangeRate: Decimal;
        PLTAmount: Decimal;
        codBarcode: code[20];
        codCustSKU: Code[20];
        ShipToName: Text[100];
        cCalcuatePlt: Boolean;
        //Bonna
        PhoneCaptionLbl: Label 'Phone: ';
    //End
    [IntegrationEvent(false, false)]
    local procedure OnBeforeLineOnAfterGetRecord(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var SalesCrMemoLine: Record "Sales Cr.Memo Line")
    begin
    end;

    local procedure GetUOMText(UOMCode: Code[10]): Text[50]
    var
        UnitOfMeasure: Record "Unit of Measure";
    begin
        if not UnitOfMeasure.Get(UOMCode) then exit(UOMCode);
        exit(UnitOfMeasure.Description);
    end;
}
