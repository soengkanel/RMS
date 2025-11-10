report 50160 "NGT_CustomerDetailedAging"
{
    DefaultLayout = RDLC;
    RDLCLayout = 'src/Reports/Companies/NGD/Layouts/RDLC/NGT_CustomerDetailedAging.rdlc';
    AdditionalSearchTerms = 'customer balance,payment due';
    Caption = 'Customer Detailed Aging - Customized';
    EnableHyperlinks = true;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(Header; "Integer")
        {
            DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));

            column(STRSUBSTNO_Text000_FORMAT_EndDate_; StrSubstNo(Text000Lbl, Format(EndDate)))
            {
            }
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName)
            {
            }
            column(Customer_TABLECAPTION_CustFilter; Customer.TableCaption + ': ' + CustFilter)
            {
            }
            column(CustFilter; CustFilter)
            {
            }
            column(Customer_Detailed_AgingCaption; Customer_Detailed_AgingCaptionLbl)
            {
            }
            column(CurrReport_PAGENOCaption; CurrReport_PAGENOCaptionLbl)
            {
            }
            column(Cust_Ledger_Entry_Posting_Date_Caption; Cust_Ledger_Entry_Posting_Date_CaptionLbl)
            {
            }
            column(Cust_Ledger_Entry_Document_No_Caption; "Cust. Ledger Entry".FieldCaption("Document No."))
            {
            }
            column(Cust_Ledger_Entry_DescriptionCaption; "Cust. Ledger Entry".FieldCaption(Description))
            {
            }
            column(Cust_Ledger_Entry_Due_Date_Caption; Cust_Ledger_Entry_Due_Date_CaptionLbl)
            {
            }
            column(OverDueMonthsCaption; OverDueMonthsCaptionLbl)
            {
            }
            column(Cust_Ledger_Entry_Remaining_Amount_Caption; "Cust. Ledger Entry".FieldCaption("Remaining Amount"))
            {
            }
            column(Cust_Ledger_Entry_Currency_Code_Caption; "Cust. Ledger Entry".FieldCaption("Currency Code"))
            {
            }
            column(Cust_Ledger_Entry_Remaining_Amt_LCY_Caption; "Cust. Ledger Entry".FieldCaption("Remaining Amt. (LCY)"))
            {
            }
            column(Customer_Phone_No_Caption; Customer.FieldCaption("Phone No."))
            {
            }
            column(Cust_Ledger_Entry_Qty_CaptionLbl; Cust_Ledger_Entry_Qty_CaptionLbl)
            {
            }
            column(Cust_Ledger_Entry_TotalQty_CaptionLbl; Cust_Ledger_Entry_TotalQty_CaptionLbl)
            {
            }
            column(Cust_Ledger_Entry_UOM_CaptionLbl; Cust_Ledger_Entry_UOM_CaptionLbl)
            {
            }
            dataitem(Customer; Customer)
            {
                PrintOnlyIfDetail = true;
                RequestFilterFields = "No.", "Customer Posting Group", "Currency Filter", "Payment Terms Code";

                column(Customer_No_; "No.")
                {
                }
                column(Customer_Name; Name)
                {
                }
                column(Customer_Phone_No_; "Phone No.")
                {
                }
                column(CustomerContact; Contact)
                {
                }
                column(EMail; "E-Mail")
                {
                }
                dataitem("Cust. Ledger Entry"; "Cust. Ledger Entry")
                {
                    DataItemLink = "Customer No." = FIELD("No."), "Global Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Global Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Currency Code" = FIELD("Currency Filter"), "Date Filter" = FIELD("Date Filter");
                    DataItemTableView = SORTING("Customer No.", "Posting Date", "Currency Code");

                    column(Cust_Ledger_Entry_Posting_Date_; Format("Posting Date"))
                    {
                    }
                    column(Cust_Ledger_Entry_Document_No_; "Document No.")
                    {
                    }
                    column(Cust_Ledger_Entry_Description; Description)
                    {
                    }
                    column(Cust_Ledger_Entry_Due_Date_; Format("Due Date"))
                    {
                    }
                    column(OverDueMonths; OverDueMonths)
                    {
                        AutoFormatExpression = "Currency Code";
                        AutoFormatType = 1;
                    }
                    column(Cust_Ledger_Entry_Remaining_Amount_; "Remaining Amount")
                    {
                        AutoFormatExpression = "Currency Code";
                        AutoFormatType = 1;
                    }
                    column(Cust_Ledger_Entry_Currency_Code_; "Currency Code")
                    {
                    }
                    column(Cust_Ledger_Entry_Remaining_Amt_LCY_; "Remaining Amt. (LCY)")
                    {
                        AutoFormatType = 1;
                    }
                    column(decLineQty; decLineQty)
                    {
                    }
                    column(decConvertedQty; decConvertedQty)
                    {
                    }
                    column(codLineUOM; codLineUOM)
                    {
                    }
                    //Triggers "Cust. Ledger Entry"
                    trigger OnAfterGetRecord()
                    begin
                        if "Due Date" = 0D then
                            OverDueMonths := 0
                        else
                            OverDueMonths := CalcFullMonthsBetweenDates("Due Date", EndDate);
                        if ("Remaining Amount" = 0) and OnlyOpen then CurrReport.Skip();
                        TempCurrencyTotalBuffer.UpdateTotal("Currency Code", "Remaining Amount", "Remaining Amt. (LCY)", Counter);
                        Clear(decConvertedQty);
                        Clear(decLineQty);
                        Clear(codLineUOM);
                        GetPostedInvoiceCreditMemoDetails("Cust. Ledger Entry", decLineQty, codLineUOM, decConvertedQty);
                        // decSubTotalQty += ldecLineTotalQty;
                        decTotalQty += decConvertedQty;
                    end;

                    trigger OnPreDataItem()
                    begin
                        if OnlyOpen then begin
                            SetRange(Open, true);
                            SetRange("Due Date", 0D, EndDate);
                        end
                        else
                            SetRange("Due Date", 0D, EndDate);
                        Counter := 0;
                        SetRange("Date Filter", 0D, EndDate);
                        SetAutoCalcFields("Remaining Amount", "Remaining Amt. (LCY)");
                    end;
                }
                dataitem("Integer"; "Integer")
                {
                    DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1 ..));

                    column(TempCurrencyTotalBuffer_Total_Amount_; TempCurrencyTotalBuffer."Total Amount")
                    {
                        AutoFormatExpression = TempCurrencyTotalBuffer."Currency Code";
                        AutoFormatType = 1;
                    }
                    column(TempCurrencyTotalBuffer_Currency_Code_; TempCurrencyTotalBuffer."Currency Code")
                    {
                    }
                    column(TempCurrencyTotalBuffer_Total_Amount_LCY_; TempCurrencyTotalBuffer."Total Amount (LCY)")
                    {
                        AutoFormatType = 1;
                    }
                    trigger OnAfterGetRecord()
                    begin
                        if Number = 1 then
                            OK := TempCurrencyTotalBuffer.Find('-')
                        else
                            OK := TempCurrencyTotalBuffer.Next <> 0;
                        if not OK then CurrReport.Break();
                        TempCurrencyTotalBuffer2.UpdateTotal(TempCurrencyTotalBuffer."Currency Code", TempCurrencyTotalBuffer."Total Amount", TempCurrencyTotalBuffer."Total Amount (LCY)", Counter1);
                    end;

                    trigger OnPostDataItem()
                    begin
                        TempCurrencyTotalBuffer.DeleteAll();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if not CustomersWithLedgerEntriesList.Contains("No.") then CurrReport.Skip();
                end;

                trigger OnPreDataItem()
                begin
                    if OnlyOpen then NumCustLedgEntriesperCust.SetFilter(OpenValue, 'TRUE');
                    if NumCustLedgEntriesperCust.Open then while NumCustLedgEntriesperCust.Read do if not CustomersWithLedgerEntriesList.Contains(NumCustLedgEntriesperCust.Customer_No) then CustomersWithLedgerEntriesList.Add(NumCustLedgEntriesperCust.Customer_No);
                end;
            }
            dataitem(Integer2; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1 ..));

                column(TempCurrencyTotalBuffer2_Currency_Code_; TempCurrencyTotalBuffer2."Currency Code")
                {
                }
                column(TempCurrencyTotalBuffer2_Total_Amount_; TempCurrencyTotalBuffer2."Total Amount")
                {
                    AutoFormatExpression = TempCurrencyTotalBuffer."Currency Code";
                    AutoFormatType = 1;
                }
                column(TempCurrencyTotalBuffer2_Total_Amount_LCY_; TempCurrencyTotalBuffer2."Total Amount (LCY)")
                {
                    AutoFormatType = 1;
                }
                column(TotalCaption; TotalCaptionLbl)
                {
                }
                column(decTotalQty; decTotalQty)
                {
                }
                trigger OnAfterGetRecord()
                begin
                    if Number = 1 then
                        OK := TempCurrencyTotalBuffer2.Find('-')
                    else
                        OK := TempCurrencyTotalBuffer2.Next <> 0;
                    if not OK then CurrReport.Break();
                end;

                trigger OnPostDataItem()
                begin
                    TempCurrencyTotalBuffer2.DeleteAll();
                end;
            }
            trigger OnPreDataItem()
            begin
                Clear(decTotalQty);
            end;
        }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field("Ending Date"; EndDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Ending Date';
                        ToolTip = 'Specifies the end of the period covered by the report (for example, 12/31/17).';
                    }
                    field(ShowOpenEntriesOnly; OnlyOpen)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Show Open Entries Only';
                        ToolTip = 'Specifies that you want to only show open entries relating to the list of the customers'' balances that are due.';
                    }
                }
            }
        }
        actions
        {
        }
        trigger OnOpenPage()
        begin
            if EndDate = 0D then EndDate := WorkDate;
        end;
    }
    labels
    {
        CustomerContactCaption = 'Contact';
    }
    trigger OnPreReport()
    var
        FormatDocument: Codeunit "Format Document";
    begin
        CustFilter := FormatDocument.GetRecordFiltersWithCaptions(Customer);
    end;

    var
        Text000Lbl: Label 'As of %1', Comment = '%1 is the as of date';
        GLSetup: Record "General Ledger Setup";
        TempCurrencyTotalBuffer: Record "Currency Total Buffer" temporary;
        TempCurrencyTotalBuffer2: Record "Currency Total Buffer" temporary;
        NumCustLedgEntriesperCust: Query "Num CustLedgEntries per Cust";
        CustomersWithLedgerEntriesList: List of [Code[20]];
        EndDate: Date;
        CustFilter: Text;
        OverDueMonths: Integer;
        OK: Boolean;
        Counter: Integer;
        Counter1: Integer;
        OnlyOpen: Boolean;
        Customer_Detailed_AgingCaptionLbl: Label 'Customer Detailed Aging';
        CurrReport_PAGENOCaptionLbl: Label 'Page';
        Cust_Ledger_Entry_Posting_Date_CaptionLbl: Label 'Posting Date';
        Cust_Ledger_Entry_Due_Date_CaptionLbl: Label 'Due Date';
        OverDueMonthsCaptionLbl: Label 'Months Due';
        TotalCaptionLbl: Label 'Total';
        Cust_Ledger_Entry_Qty_CaptionLbl: Label 'Qty.';
        Cust_Ledger_Entry_UOM_CaptionLbl: Label 'UOM';
        Cust_Ledger_Entry_TotalQty_CaptionLbl: Label 'Total Qty.';
        decTotalQty: Decimal;
        decConvertedQty: Decimal;
        decLineQty: Decimal;
        codLineUOM: Code[20];

    procedure InitializeRequest(SetEndDate: Date; SetOnlyOpen: Boolean)
    begin
        EndDate := SetEndDate;
        OnlyOpen := SetOnlyOpen;
    end;

    local procedure CalcFullMonthsBetweenDates(FromDate: Date; ToDate: Date): Integer
    var
        FullMonths: Integer;
        LeftOverDays: Integer;
    begin
        FullMonths := (Date2DMY(ToDate, 3) - Date2DMY(FromDate, 3)) * 12 + Date2DMY(ToDate, 2) - Date2DMY(FromDate, 2) - 1;
        if Date2DMY(ToDate, 1) = Date2DMY(CalcDate('<CM>', ToDate), 1) then
            FullMonths += 1
        else
            LeftOverDays := Date2DMY(ToDate, 1);
        if Date2DMY(FromDate, 1) - LeftOverDays <= 1 then FullMonths += 1;
        exit(FullMonths);
    end;

    local procedure GetPostedInvoiceCreditMemoDetails(pCustLedgerEntry: Record "Cust. Ledger Entry"; var pQty: Decimal; var pUOM: Code[20]; var pConvertedQty: Decimal)
    var
        LrecSalesInvLine: Record "Sales Invoice Line";
        LrecSalesInvLine2: Record "Sales Invoice Line";
        LrecSalesCrMemoLine: Record "Sales Cr.Memo Line";
        LrecSalesCrMemoLine2: Record "Sales Cr.Memo Line";
        LrecItemUnitOfMeasure: Record "Item Unit of Measure";
        lDefaultUOM: Text[50];
        lbolHasDiffUOM: Boolean;
        lUOM: Text[50];
    begin
        lDefaultUOM := 'CASE';
        lbolHasDiffUOM := false;
        GLSetup.Get();
        case pCustLedgerEntry."Document Type" of
            pCustLedgerEntry."Document Type"::Invoice:
                begin
                    //Check line if has different UOM
                    Clear(LrecSalesInvLine2);
                    LrecSalesInvLine2.SetRange("Document No.", pCustLedgerEntry."Document No.");
                    LrecSalesInvLine2.SetRange("Posting Date", pCustLedgerEntry."Posting Date");
                    LrecSalesInvLine2.SetRange(Type, LrecSalesInvLine2.Type::Item);
                    if LrecSalesInvLine2.FindSet() then
                        repeat
                            lUOM := LrecSalesInvLine2."Unit of Measure Code";
                            if pUOM <> LrecSalesInvLine2."Unit of Measure Code" then lbolHasDiffUOM := true;
                        until LrecSalesInvLine2.Next() = 0;
                    LrecSalesInvLine.reset;
                    LrecSalesInvLine.SetRange("Document No.", pCustLedgerEntry."Document No.");
                    LrecSalesInvLine.SetRange("Posting Date", pCustLedgerEntry."Posting Date");
                    if LrecSalesInvLine.Find('-') then
                        repeat
                            if LrecSalesInvLine.Type = LrecSalesInvLine.Type::Item then
                                if lbolHasDiffUOM THEN begin
                                    pUOM := lDefaultUOM;
                                    if LrecItemUnitOfMeasure.Get(LrecSalesInvLine."No.", lDefaultUOM) then begin
                                        pQty += (LrecSalesInvLine.Quantity * LrecSalesInvLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                        pConvertedQty += (LrecSalesInvLine.Quantity * LrecSalesInvLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                    end;
                                end
                                ELSE begin
                                    pQty += LrecSalesInvLine.Quantity;
                                    pUOM := LrecSalesInvLine."Unit of Measure";
                                    if LrecSalesInvLine."Unit of Measure Code" <> lDefaultUOM then begin
                                        if LrecItemUnitOfMeasure.Get(LrecSalesInvLine."No.", lDefaultUOM) then pConvertedQty += (LrecSalesInvLine.Quantity * LrecSalesInvLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                    end
                                    else
                                        pConvertedQty += LrecSalesInvLine.Quantity;
                                end;
                        until LrecSalesInvLine.Next() = 0;
                end;
            pCustLedgerEntry."Document Type"::"Credit Memo":
                begin
                    //Check line if has different UOM
                    Clear(LrecSalesCrMemoLine2);
                    LrecSalesCrMemoLine2.SetRange("Document No.", pCustLedgerEntry."Document No.");
                    LrecSalesCrMemoLine2.SetRange("Posting Date", pCustLedgerEntry."Posting Date");
                    LrecSalesCrMemoLine2.SetRange(Type, LrecSalesCrMemoLine2.Type::Item);
                    if LrecSalesCrMemoLine2.FindSet() then
                        repeat
                            lUOM := LrecSalesCrMemoLine2."Unit of Measure Code";
                            if pUOM <> LrecSalesCrMemoLine2."Unit of Measure Code" then lbolHasDiffUOM := true;
                        until LrecSalesCrMemoLine2.Next() = 0;
                    LrecSalesCrMemoLine.reset;
                    LrecSalesCrMemoLine.SetRange("Document No.", pCustLedgerEntry."Document No.");
                    LrecSalesCrMemoLine.SetRange("Posting Date", pCustLedgerEntry."Posting Date");
                    if LrecSalesCrMemoLine.Find('-') then
                        repeat
                            if LrecSalesCrMemoLine.Type = LrecSalesCrMemoLine.Type::Item then
                                if lbolHasDiffUOM THEN begin
                                    pUOM := lDefaultUOM;
                                    if LrecItemUnitOfMeasure.Get(LrecSalesCrMemoLine."No.", lDefaultUOM) then begin
                                        pQty += (LrecSalesCrMemoLine.Quantity * LrecSalesCrMemoLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                        pConvertedQty += (LrecSalesCrMemoLine.Quantity * LrecSalesCrMemoLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                    end;
                                end
                                ELSE begin
                                    pQty += LrecSalesCrMemoLine.Quantity;
                                    pUOM := LrecSalesCrMemoLine."Unit of Measure";
                                    if LrecSalesCrMemoLine."Unit of Measure Code" <> lDefaultUOM then begin
                                        if LrecItemUnitOfMeasure.Get(LrecSalesCrMemoLine."No.", lDefaultUOM) then pConvertedQty += (LrecSalesCrMemoLine.Quantity * LrecSalesCrMemoLine."Qty. per Unit of Measure") / LrecItemUnitOfMeasure."Qty. per Unit of Measure";
                                    end
                                    else
                                        pConvertedQty += LrecSalesCrMemoLine.Quantity;
                                end;
                        until LrecSalesCrMemoLine.Next() = 0;
                end;
        end;
        if pQty <> Round(pQty, 1) then pQty := Round(pQty, GLSetup."Amount Rounding Precision");
        if pConvertedQty <> Round(pConvertedQty, 1) then pConvertedQty := Round(pConvertedQty, GLSetup."Amount Rounding Precision");
    end;
}
