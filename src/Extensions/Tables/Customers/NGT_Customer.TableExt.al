tableextension 50150 "NGT_Customer" extends Customer
{
    fields
    {
        field(50000; NameKH; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50001; AddressKH; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }

        field(50150; NG_OutstandingOrdersLCY; Decimal)
        {
            AccessByPermission = TableData "Sales Shipment Header" = R;
            AutoFormatType = 1;
            CalcFormula = Sum("Sales Line"."Outstanding Amount (LCY)" WHERE("Document Type" = CONST(Order), "Bill-to Customer No." = FIELD("No."), "Shortcut Dimension 1 Code" = FIELD("Global Dimension 1 Filter"), "Shortcut Dimension 2 Code" = FIELD("Global Dimension 2 Filter"), "Currency Code" = FIELD("Currency Filter"), NG_Status = FILTER(<> Open)));
            Caption = 'Outstanding Orders (No Open SO)';
            Editable = false;
            FieldClass = FlowField;
        }
        field(50151; NG_OldCreditLimit; Decimal)
        {
            AutoFormatType = 1;
            Caption = 'Old - Credit Limit (LCY)';
        }
        field(50152; NG_NewCreditLimit; Decimal)
        {
            AutoFormatType = 1;
            Caption = 'New - Credit Limit (LCY)';
        }
        field(50153; FOCCustomer; Boolean)
        {
            Caption = 'FOC Customer';
            trigger OnValidate()
            begin
                if Rec."FOCCustomer" then begin
                    // Set Prices Including VAT to true
                    Rec.Validate("Prices Including VAT", true);
                    // Ensure Reserve is always set to 'Always'
                    Rec.Validate(Reserve, Reserve::Always);
                end else begin
                    // Set Prices Including VAT to true
                    Rec.Validate("Prices Including VAT", false);

                    // Ensure Reserve is always set to 'Always'
                    Rec.Validate(Reserve, Reserve::Never);
                end;
            end;
        }

        /*
        modify("No.")
        {
            
            trigger OnAfterValidate()
            var
                Usage: Enum "Report Selection Usage";
            begin
                CreateDocumentLayout(Usage::"S.Invoice");
            end;
            
        }
        modify("VAT Registration No.")
        {
            trigger OnAfterValidate()
            var
                Usage: Enum "Report Selection Usage";
            begin
                CreateDocumentLayout(Usage::"S.Invoice");
            end;
        }*/
    }

    procedure CalcAvailableCreditNoOpenSO(): Decimal
    begin
        CalcFields("Outstanding Orders (LCY)", NG_OutstandingOrdersLCY);
        exit(CalcAvailableCreditUI() + Rec."Outstanding Orders (LCY)" - Rec.NG_OutstandingOrdersLCY);
    end;

    /*

    procedure CreateDocumentLayout(Usage: Enum "Report Selection Usage")
    var
        CustomReportSelection: Record "Custom Report Selection";
        ReportSelections: Record "Report Selections";
        CustomReportLayout: Record "Custom Report Layout";
        SalesSetup: Record "Sales & Receivables Setup";
    begin
        SalesSetup.Get;
        IF Usage <> Usage::"S.Invoice" then
            exit;
        If (COPYSTR("No.", 1, 3) = 'AWS') and ("VAT Registration No." = '') then begin

            SalesSetup.Testfield("AWS Report ID");
            SalesSetup.TestField("AWS Custom Report Layout Code");

            ReportSelections.Setrange(Usage, Usage);
            If ReportSelections.find('-') then begin
                CustomReportSelection.SetRange("Source Type", database::Customer);
                CustomReportSelection.SetRange("Source No.", "No.");
                CustomReportSelection.SetRange(Usage, ReportSelections.Usage);
                If CustomReportSelection.find('-') then begin
                    CustomReportSelection.validate("Report ID", SalesSetup."AWS Report ID");
                    CustomReportSelection.validate("Custom Report Layout Code", SalesSetup."AWS Custom Report Layout Code");
                    //CustomReportSelection.Validate("Send To Email", "E-Mail");
                    //CustomReportSelection.validate("Use for Email Attachment", ReportSelections."Use for Email Attachment");
                    //CustomReportSelection.validate("Use for Email Body", ReportSelections."Use for Email Body");
                    //CustomReportSelection.validate("Email Body Layout Code", ReportSelections."Email Body Layout Code");
                    CustomReportSelection.modify;
                end else begin
                    CustomReportSelection.validate("Source Type", database::Customer);
                    CustomReportSelection.validate("Source No.", "No.");
                    CustomReportSelection.validate(Usage, ReportSelections.Usage);
                    CustomReportSelection.validate("Report ID", SalesSetup."AWS Report ID");
                    CustomReportSelection.validate("Custom Report Layout Code", SalesSetup."AWS Custom Report Layout Code");
                    //CustomReportSelection.Validate("Send To Email", "E-Mail");
                    //CustomReportSelection.validate("Use for Email Attachment", ReportSelections."Use for Email Attachment");
                    //CustomReportSelection.validate("Use for Email Body", ReportSelections."Use for Email Body");
                    //CustomReportSelection.validate("Email Body Layout Code", ReportSelections."Email Body Layout Code");
                    CustomReportSelection.Insert;
                end;
            end;
        end else begin
            ReportSelections.Setrange(Usage, Usage);
            If ReportSelections.find('-') then begin
                CustomReportSelection.SetRange("Source Type", database::Customer);
                CustomReportSelection.SetRange("Source No.", "No.");
                CustomReportSelection.SetRange(Usage, ReportSelections.Usage);
                If CustomReportSelection.find('-') then
                    CustomReportSelection.Delete(true);
            end;
        end;
    end;
    */
}