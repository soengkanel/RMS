report 50141 "PLT Report"
{
    ApplicationArea = All;
    ExcelLayout = 'src/Reports/Companies/NGD/Layouts/Excels/PLTReport.xlsx';
    Caption = 'PLT Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = Excel;
    dataset
    {
        dataitem(Entry; "G/L Entry")
        {
            DataItemTableView = sorting("Posting Date") where("G/L Account No." = filter(<> ''));
            //RequestFilterFields = "Posting Date", "G/L Account No.";

            column(GLAccountNo; "G/L Account No.") { }
            column(DocumentNo; "Document No.") { }
            column(Description; Description) { }
            column(Amount; Amount) { }
            column(PostingDate; "Posting Date") { }
            trigger OnPreDataItem()
            begin
                // Validate if PLT Payable Account No is provided
                if "PLT Payable Account No" = '' then
                    Error('Please select a valid G/L Account No.');

                // Apply additional filters only if Start Date and End Date are provided
                if ("Start Date" <> 0D) and ("End Date" <> 0D) then begin
                    if "Start Date" > "End Date" then
                        Error('Start Date cannot be greater than End Date.');
                    SetRange("Posting Date", "Start Date", "End Date");
                end else if ("Start Date" <> 0D) or ("End Date" <> 0D) then
                        Error('Please provide both Start Date and End Date.');

                // Apply filter for PLT Payable Account No if not already filtered via RequestFilterFields
                if GetFilter("G/L Account No.") = '' then
                    SetRange("G/L Account No.", "PLT Payable Account No");

                // Set current key to ensure sorting by date
                SetCurrentKey("Posting Date");
            end;

            trigger OnAfterGetRecord()
            begin
                totalAmount += Amount;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field("Start Date"; "Start Date")
                    {
                        Caption = 'Start Date';
                        ApplicationArea = All;
                    }
                    field("End Date"; "End Date")
                    {
                        Caption = 'End Date';
                        ApplicationArea = All;
                    }
                    field("PLT Payable Account No"; "PLT Payable Account No")
                    {
                        Caption = 'PLT Payable Account No';
                        ApplicationArea = All;
                        TableRelation = "G/L Account" where("Account Type" = filter(Posting));

                        trigger OnValidate()
                        begin
                            if "PLT Payable Account No" = '' then
                                Error('Please select a valid G/L Account No.');
                        end;
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        // Initialize total amount
        totalAmount := 0;
    end;

    var
        "Start Date": Date;
        "End Date": Date;
        "PLT Payable Account No": Code[20];
        totalAmount: Decimal;
}