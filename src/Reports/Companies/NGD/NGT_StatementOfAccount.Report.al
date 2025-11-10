report 50165 "NGT_StatementOfAccount"
{
    ApplicationArea = All;
    WordLayout = 'src/Reports/Companies/NGD/Layouts/Words/NGT_StatementOfAccount.docx';
    Caption = 'Statement of Account';
    DefaultLayout = Word;
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = SORTING("No.");
            PrintOnlyIfDetail = true;
            RequestFilterFields = "No.", "Search Name", "Currency Filter";

            column(CustomerNameKH; Customer."Name 2")
            {
            }
            column(CustomerName; Customer.Name)
            {
            }
            column(CustomerAddressKH; Customer."Address 2")
            {
            }
            column(CustomerAddress; Customer.Address)
            {
            }
            column(CustomerVATTIN; Customer."VAT Registration No.")
            {
            }
            column(CustomerPhone; Customer."Phone No.")
            {
            }
            column(PrintedDate; Format(PrintDate, 0, 4))
            {
            }
            column(CustomerPaymentTerms; Customer."Payment Terms Code")
            {
            }
            column(CompanyPic; DummyCompanyInfo.Picture)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyNameKH; CompanyInfo.NameKH)
            {
            }
            column(CompanyVATRegNo; CompanyInfo."VAT Registration No.")
            {
            }
            column(CompanyAddressKH; CompanyInfo.AddressKH)
            {
            }
            column(CompanyPhone; CompanyInfo."Phone No.")
            {
            }
            column(CompanyEmail; CompanyInfo."E-Mail")
            {
            }
            column(ReportTitle; ReportTitle)
            {
            }
            dataitem(CustomerLedgerEntries; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = FIELD("No.");
                DataItemLinkReference = Customer;
                DataItemTableView = SORTING("Customer No.", "Posting Date", "Currency Code") where("Document Type" = FILTER(Invoice | "Credit Memo"));

                column(LineNo; lineSequenceNumber)
                {
                }
                column(InvoiceDate; Format(CustomerLedgerEntries."Posting Date"))
                {
                }
                column(DocumentNo; CustomerLedgerEntries."Document No.")
                {
                }
                column(ShipToName; ShipToName)
                {
                }
                column(YourReferenceNo; YourReferenceNo)
                {
                }
                column(LineAmount; RemainingAmount)
                {
                    AutoFormatExpression = "Currency Code";
                    AutoFormatType = 1;
                }
                trigger OnPreDataItem()
                begin
                    FirstLineHasBeenOutput := false;
                    DummyCompanyInfo.Picture := CompanyInfo.Picture;
                    linesequenceNumber := 0;
                    RemainingAmount := 0;
                    CustomerLedgerEntries.SetFilter("Document Type", '%1|%2', "Document Type"::Invoice, "Document Type"::"Credit Memo");
                    CustomerLedgerEntries.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
                end;

                trigger OnAfterGetRecord()
                var
                    lSalesInvHeader: Record "Sales Invoice Header";
                    lSalesCrMemoHdr: Record "Sales Cr.Memo Header";
                begin
                    CustomerLedgerEntries.SetFilter("Document Type", '%1|%2', "Document Type"::Invoice, "Document Type"::"Credit Memo");
                    CustomerLedgerEntries.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
                    //CustomerLedgerEntries.FindSet();
                    ShipToName := '';
                    YourReferenceNo := '';
                    linesequenceNumber += 1;
                    if FirstLineHasBeenOutput then Clear(DummyCompanyInfo.Picture);
                    FirstLineHasBeenOutput := true;
                    CustomerLedgerEntries.CalcFields("Remaining Amt. (LCY)");
                    RemainingAmount := CustomerLedgerEntries."Remaining Amt. (LCY)";
                    decTotalAmount += RemainingAmount;
                    case CustomerLedgerEntries."Document Type" of
                        CustomerLedgerEntries."Document Type"::Invoice:
                            if lSalesInvHeader.Get(CustomerLedgerEntries."Document No.") then begin
                                ShipToName := lSalesInvHeader."Ship-to Name";
                                YourReferenceNo := lSalesInvHeader."Your Reference";
                            end;
                        CustomerLedgerEntries."Document Type"::"Credit Memo":
                            if lSalesCrMemoHdr.Get(CustomerLedgerEntries."Document No.") then begin
                                ShipToName := lSalesCrMemoHdr."Ship-to Name";
                                YourReferenceNo := lSalesCrMemoHdr."Your Reference";
                            end;
                    end;
                    //Message(Format(CustomerLedgerEntries."Document Type"));
                end;
            }
            dataitem(Totals; Integer)
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));

                column(TotalAmount; decTotalAmount)
                {
                }
                column(Rebate; Rebate)
                {
                }
                column(TotalAfterRebate; decTotalAmount - Rebate)
                {
                }
                trigger OnPreDataItem()
                begin
                    //Rebate := (decTotalAmount * (1.5 / 100)); //sth
                    Rebate := (decTotalAmount * (Rebate2 / 100));
                end;
            }
            trigger OnPreDataItem()
            begin
                FirstLineHasBeenOutput := false;
                decTotalAmount := 0;
                PrintDate := CALCDATE('CM', EndDate); //sth
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field("Start Date"; StartDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                        ShowMandatory = true;
                    }
                    field("End Date"; EndDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the date to which the report or batch job processes information.';
                        ShowMandatory = true;
                    }
                    field("Rebate %"; Rebate2)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Rebate %';
                        ToolTip = 'Specifies Rebate % Calculation';
                        ShowMandatory = true;
                    }
                }
                group("Output Options")
                {
                    Caption = 'Output Options';

                    field(ReportOutput; SupportedOutputMethod)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Report Output';
                        OptionCaption = 'Print,Preview,Word,PDF,Email,XML - RDLC layouts only', Comment = 'Each item is a verb/action - to print, to preview, to export to Word, export to PDF, send email, export to XML for RDLC layouts only';
                        ToolTip = 'Specifies the output of the scheduled report, such as PDF or Word.';

                        trigger OnValidate()
                        var
                            CustomLayoutReporting: Codeunit "Custom Layout Reporting";
                        begin
                            ShowPrintIfEmailIsMissing := (SupportedOutputMethod = SupportedOutputMethod::Email);
                            case SupportedOutputMethod of
                                SupportedOutputMethod::Print:
                                    ChosenOutputMethod := CustomLayoutReporting.GetPrintOption;
                                SupportedOutputMethod::Preview:
                                    ChosenOutputMethod := CustomLayoutReporting.GetPreviewOption;
                                SupportedOutputMethod::Word:
                                    ChosenOutputMethod := CustomLayoutReporting.GetWordOption;
                                SupportedOutputMethod::PDF:
                                    ChosenOutputMethod := CustomLayoutReporting.GetPDFOption;
                                SupportedOutputMethod::Email:
                                    ChosenOutputMethod := CustomLayoutReporting.GetEmailOption;
                                SupportedOutputMethod::XML:
                                    ChosenOutputMethod := CustomLayoutReporting.GetXMLOption;
                            end;
                        end;
                    }
                    field(ChosenOutput; ChosenOutputMethod)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Chosen Output';
                        ToolTip = 'Specifies how to output the report, such as Print or Excel.';
                        Visible = false;
                    }
                }
            }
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
        IF CountryRegion.Get(CompanyInfo."Country/Region Code") then;
        CompanyAddress := CompanyInfo.Address + ' ' + CompanyInfo."Address 2" + ' ' + CompanyInfo.City;
        ReportTitle := 'Statement of Account';
    end;

    trigger OnPostReport()
    var
        CusNo: Code[20];
    begin
        if not IsReportInPreviewMode then
            foreach CusNo in PrintedCustomersList do if Customer.Get(CusNo) then begin
                    Customer."Last Statement No." := Customer."Last Statement No." + 1;
                    Customer.Modify();
                end;
    end;

    var
        GLSetup: Record "General Ledger Setup";
        CompanyInfo: Record "Company Information";
        DummyCompanyInfo: Record "Company Information";
        CountryRegion: Record "Country/Region";
        FirstLineHasBeenOutput: Boolean;
        CompanyAddress: Text[250];
        ReportTitle: Text[30];
        PrintedCustomersList: List of [Code[20]];
        StartDate: Date;
        EndDate: Date;
        Rebate: Decimal; //sth
        TotalAfterRebate: Decimal; //sth
        PrintDate: Date; //sth
        decTotalAmount: Decimal;
        RemainingAmount: Decimal;
        BlankStartDateErr: Label 'Start Date must have a value.';
        BlankEndDateErr: Label 'End Date must have a value.';
        StartDateLaterTheEndDateErr: Label 'Start date must be earlier than End date.';
        SupportedOutputMethod: Option Print,Preview,Word,PDF,Email,XML;
        ChosenOutputMethod: Integer;
        ShowPrintIfEmailIsMissing: Boolean;
        linesequenceNumber: Integer;
        ShipToName: Text; //sth
        YourReferenceNo: Text; //sth
        Rebate2: Decimal;

    local procedure IsReportInPreviewMode(): Boolean
    var
        MailManagement: Codeunit "Mail Management";
    begin
        exit(CurrReport.Preview or MailManagement.IsHandlingGetEmailBody);
    end;

    local procedure VerifyDates()
    begin
        if StartDate = 0D then Error(BlankStartDateErr);
        if EndDate = 0D then Error(BlankEndDateErr);
        if StartDate > EndDate then Error(StartDateLaterTheEndDateErr);
    end;
}
