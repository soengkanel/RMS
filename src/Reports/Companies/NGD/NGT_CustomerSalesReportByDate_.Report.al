report 50000 "Customer Sales Report by Date"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    Caption = 'Customer Sales Report by Date';
    RDLCLayout = 'src/Reports/Companies/NGD/Layouts/RDLC/Customer Sales Report by Date.rdlc';

    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Customer Posting Group";

            column(CustNo; Customer."No.")
            {
            }
            column(CustName; Customer."Name")
            {
            }
            column(CustGroup; Customer."Customer Posting Group")
            {
            }
            column(CustAddress; Customer."Address" + ' ' + Customer."Address 2")
            {
            }
            column(CustCity; Customer."Post Code" + ' ' + Customer."City")
            {
            }
            column(CustPhoneNo; Customer."Phone No.")
            {
            }
            column(FORMAT_TODAY_0_4_; FORMAT(TODAY, 0, 4))
            {
            }
            column(COMPANYNAME; COMPANYPROPERTY.DISPLAYNAME)
            {
            }
            column(CustGroupTotallbl; CustGroupTotallbl)
            {
            }
            column(GETFILTERS; GETFILTERS)
            {
            }
            column(Item1; Item[1])
            {
            }
            column(Item2; Item[2])
            {
            }
            column(Item3; Item[3])
            {
            }
            column(Item4; Item[4])
            {
            }
            column(Item5; Item[5])
            {
            }
            column(Item6; Item[6])
            {
            }
            column(Item7; Item[7])
            {
            }
            column(Item8; Item[8])
            {
            }
            column(Item9; Item[9])
            {
            }
            column(Item10; Item[10])
            {
            }
            column(Item11; Item[11])
            {
            }
            column(Item12; Item[12])
            {
            }
            column(Item13; Item[13])
            {
            }
            dataitem(SalesInvHeader; "Sales Invoice Header")
            {
                DataItemLinkReference = Customer;
                DataItemTableView = SORTING("No.");
                DataItemLink = "Bill-to Customer No." = FIELD("No.");

                column(InvoiceNo; "No.")
                {
                }
                column(PostingDate; FORMAT("Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'))
                {
                }
                column(PromisedDeliveryDate; FORMAT("Shipment Date", 0, '<Day,2>-<Month,2>-<Year4>'))
                {
                }
                column(SalesQty1; SalesQty[1])
                {
                }
                column(SalesQty2; SalesQty[2])
                {
                }
                column(SalesQty3; SalesQty[3])
                {
                }
                column(SalesQty4; SalesQty[4])
                {
                }
                column(SalesQty5; SalesQty[5])
                {
                }
                column(SalesQty6; SalesQty[6])
                {
                }
                column(SalesQty7; SalesQty[7])
                {
                }
                column(SalesQty8; SalesQty[8])
                {
                }
                column(SalesQty9; SalesQty[9])
                {
                }
                column(SalesQty10; SalesQty[10])
                {
                }
                column(SalesQty11; SalesQty[11])
                {
                }
                column(SalesQty12; SalesQty[12])
                {
                }
                column(SalesQty13; SalesQty[13])
                {
                }
                column(TotalSalesQty; TotalSalesQty)
                {
                }
                column(SalesAmt; ValueEntry."Sales Amount (Actual)")
                {
                }
                trigger OnPreDataItem()
                begin
                    IF Customer.getfilter("Date Filter") <> '' then SETFILTER("Posting Date", Customer.getfilter("Date Filter"));
                end;

                trigger OnAfterGetRecord()
                var
                    SalesInvLine: Record "Sales Invoice Line";
                    ItemUOM: Record "Item Unit of Measure";
                    ItemArray: Integer;
                begin
                    Clear(SalesQty);
                    clear(TotalSalesQty);
                    SalesInvLine.SETRANGE("Document No.", SalesInvHeader."No.");
                    SalesInvLine.SETRANGE(Type, SalesInvLine.Type::Item);
                    SalesInvLine.SETfilter("No.", '<>%1', '');
                    IF SalesInvLine.Find('-') THEN
                        repeat
                            CASE SalesInvLine."No." of
                                '10060943':
                                    ItemArray := 1;
                                '10062217':
                                    ItemArray := 2;
                                '10082344':
                                    ItemArray := 3;
                                '10096629':
                                    ItemArray := 4;
                                '10096661':
                                    ItemArray := 5;
                                '10067178':
                                    ItemArray := 6;
                                '10067149':
                                    ItemArray := 7;
                                '10073332':
                                    ItemArray := 8;
                                '10079621':
                                    ItemArray := 9;
                                '10090258':
                                    ItemArray := 10;
                                '10087512':
                                    ItemArray := 11;
                                '10078519':
                                    ItemArray := 12;
                                '10064886':
                                    ItemArray := 13;
                            END;
                            IF ItemArray <> 0 then begin
                                clear(ItemUOM);
                                ItemUOM.Setrange("Item NO.", SalesInvLine."No.");
                                ItemUOM.Setrange("Code", 'CASE');
                                IF ItemUOM.find('-') then begin
                                    SalesQty[ItemArray] += SalesInvLine."Quantity" / ItemUOM."Qty. per Unit of Measure";
                                    TotalSalesQty += SalesInvLine."Quantity" / ItemUOM."Qty. per Unit of Measure";
                                end;
                            end;
                        Until SalesInvLine.next = 0;
                    clear(ValueEntry);
                    ValueEntry.SetCurrentKey("Document No.", "Posting Date");
                    ValueEntry.SETRANGE("Document No.", SalesInvHeader."No.");
                    ValueEntry.SETRANGE("Posting Date", SalesInvHeader."Posting Date");
                    ValueEntry.CalcSums("Sales Amount (Actual)");
                end;
            }
            trigger OnAfterGetRecord()
            begin
                CustGroupTotallbl := 'TOTAL ' + "Customer Posting Group" + ' VOLUME';
                Item[1] := 'ORIGINAL';
                Item[2] := 'SPHERE';
                Item[3] := 'DS90';
                Item[4] := 'SPHERE90';
                Item[5] := 'SIGNATURE';
                Item[6] := 'RED';
                Item[7] := 'GOLD';
                Item[8] := 'MENTHOL';
                Item[9] := 'COOL';
                Item[10] := 'ORIGINAL';
                Item[11] := 'TROPICAL';
                Item[12] := 'NAT.';
                Item[13] := 'LIB.';
            end;

            trigger OnPreDataItem()
            begin
                IF StartDate = 0D then ERROR('Please input Start Date');
                IF EndDate = 0D then ERROR('Please input End Date');
                SETFILTER("Date Filter", '%1..%2', StartDate, EndDate);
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

                    field(StartDate; StartDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Start Date';
                    }
                    field(EndDate; EndDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'End Date';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            StartDate := DMY2Date(1, Date2DMY(WORKDATE, 2), Date2DMY(WORKDATE, 3));
            EndDate := CalcDate('CM', WORKDATE);
        end;
    }
    labels
    {
    }
    var
        GLSetup: Record "General Ledger Setup";
        CompanyInfo: Record "Company Information";
        TempCust: Record "Customer";
        CurrExchRate: Record "Currency Exchange Rate";
        Currency: Record "Currency";
        FormatAddr: Codeunit "Format Address";
        JnlLineRemainingAmount: Decimal;
        AmountRoundingPrecision: Decimal;
        PmdDiscRec: Decimal;
        PmtDiscInvCurr: Decimal;
        PaidAmount: Decimal;
        AppliedDebitAmounts: Decimal;
        CustTotal: Decimal;
        CustomerAddr: array[8] of Text[100];
        CompanyAddr: array[8] of Text[100];
        CheckNo: Code[20];
        RemittanceAdviceCaptionLbl: Label 'Remittance Advice';
        PhoneNoCaptionLbl: Label 'Phone No.';
        FaxNoCaptionLbl: Label 'Fax No.';
        VATRegNoCaptionLbl: Label 'VAT Reg. No.';
        BankCaptionLbl: Label 'Bank';
        SortCodeCaptionLbl: Label 'Sort Code';
        AccNoCaptionLbl: Label 'Account No.';
        OriginalAmtCaptionLbl: Label 'Original Amount';
        DocumentDateCaptionLbl: Label 'Document Date';
        YourDocumentNoCaptionLbl: Label 'Your Document No.';
        DocTypeCaptionLbl: Label 'Doc. Type';
        OurDocumentNoCaptionLbl: Label 'Our Document No.';
        RemainingAmountCaptionLbl: Label 'Remaining Amount';
        PmtDiscReceivedCaptionLbl: Label 'Pmt. Disc. Received';
        PaymentCurrAmtCaptionLbl: Label 'Payment Curr. Amount';
        CurrCodeCaptionLbl: Label 'Curr. Code';
        TotalCaptionLbl: Label 'Total';
        Item: array[100] of Code[20];
        SalesQty: array[100] of Decimal;
        TotalSalesQty: Decimal;
        ValueEntry: Record "Value Entry";
        CustGroupTotallbl: Text;
        StartDate: Date;
        EndDate: Date;
}
