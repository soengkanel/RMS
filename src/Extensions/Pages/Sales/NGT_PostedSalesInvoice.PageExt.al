//boss
pageextension 50180 "NGT_PostedSalesInvoice" extends "Posted Sales Invoices"
{
    layout
    {
        addbefore("Sell-to Customer No.")
        {
            field(FOCCustomer; Rec."FOCCustomer")
            {
                Caption = 'FOC Customer';
                ShowMandatory = true;
                Style = Strong;
                ApplicationArea = All;
                Importance = Promoted;
                Visible = true;
            }
        }
        addafter(Closed)
        {
            field("Posted Tax Document No."; rec."Posted Tax Document No.")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter(Print)
        {
            action(NGC_PrintToWord)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Print to Word';
                Ellipsis = true;
                Image = Print;
                Promoted = true;
                PromotedCategory = Category6;
                ToolTip = 'Prepare to print the document in Word file. A report request window for the document opens where you can specify what to include on the print-out.';

                trigger OnAction()
                begin
                    SendRecordsToPrint();
                end;
            }
        }
    }
    local procedure SendRecordsToPrint()
    var
        CustomReportSelection: Record "Custom Report Selection";
        SalesInvHeader: Record "Sales Invoice Header";
        ReportSelections: Record "Report Selections";
        RecRef: RecordRef;
        NGFunctionality: Codeunit NGT_EventMgmt;
        UserSetup: Record "User Setup";
    begin
        UserSetup.SetRange("User ID", UserId);
        if UserSetup.FindFirst() then begin
            if UserSetup."Run PSI Report" = false then Error('You do not have permission to run');
        end
        else begin
            Error('You do not have permission to run');
        end;
        SalesInvHeader := Rec;
        CurrPage.SetSelectionFilter(SalesInvHeader);
        RecRef.GetTable(SalesInvHeader);
        Clear(CustomReportSelection);
        CustomReportSelection.SetRange("Source Type", Database::Customer);
        CustomReportSelection.SetRange("Source No.", SalesInvHeader."Sell-to Customer No.");
        CustomReportSelection.SetRange(Usage, CustomReportSelection.Usage::"S.Invoice");
        if CustomReportSelection.FindFirst() then begin
            CustomReportSelection.CalcFields("Report Caption");
            NGFunctionality.PrintToWord(CustomReportSelection."Custom Report Layout Code", CustomReportSelection."Report ID", CustomReportSelection."Report Caption", RecRef)
        end
        else begin
            Clear(ReportSelections);
            ReportSelections.SetRange(Usage, ReportSelections.Usage::"S.Invoice");
            if ReportSelections.FindFirst() then begin
                ReportSelections.CalcFields("Report Caption");
                NGFunctionality.PrintToWord(ReportSelections."Custom Report Layout Code", ReportSelections."Report ID", ReportSelections."Report Caption", RecRef);
            end;
        end;
    end;
}
