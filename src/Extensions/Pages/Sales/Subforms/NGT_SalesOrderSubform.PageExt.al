pageextension 50183 "NGT_SalesOrderSubform" extends "Sales Order Subform"
{
    layout
    {
        addafter(Description)
        {
            field(Comment; Rec.Comment)
            {
                ApplicationArea = All;
                Caption = 'Comment';
                Editable = true;
            }
        }
        addlast(Control1)
        {
            field("FIFO Unit Cost"; Rec."FIFO Unit Cost")
            {
                ApplicationArea = All;
                Caption = 'FIFO Unit Cost';
                Description = 'FIFO Unit Cost';
                ToolTip = 'Displays the FIFO Unit Cost associated with this reservation.';
                DecimalPlaces = 0 : 5;
                Visible = true;
                Editable = false;
            }
        }
        addlast(Control28)
        {
            field("TotalQuantity"; TotalQuantity)
            {
                Caption = 'Total Quantity';
                ApplicationArea = All;
                Editable = false;
            }
            field("NumberOfLine"; NumberOfLine)
            {
                Caption = 'Number Of Line';
                ApplicationArea = All;
                Editable = false;
            }
        }

        // Add changes to page layout here
        modify("Unit Price")
        {
            Editable = false;
            QuickEntry = true;
        }
        modify("Line Amount")
        {
            Editable = false;
        }
        modify("Shipment Date")
        {
            Editable = false;
        }
    }
    var
        myInt: Integer;

    local procedure GetAvailableCreditLimitNoOpenSO(parCustomer: Record Customer; parAvailableCredit: Decimal): Decimal
    begin
        parCustomer.CalcFields("Outstanding Orders (LCY)", NG_OutstandingOrdersLCY);
        exit(parAvailableCredit + parCustomer."Outstanding Orders (LCY)" - parCustomer.NG_OutstandingOrdersLCY);
    end;

    //Start Add Total Qunatity and Number Of Line
    trigger OnAfterGetCurrRecord()
    begin
        UpdateTotalQtyAndNumberOfLine();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        UpdateTotalQtyAndNumberOfLine();
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        UpdateTotalQtyAndNumberOfLine();
    end;

    var
        TotalQuantity: Decimal;
        NumberOfline: Integer;

    procedure UpdateTotalQtyAndNumberOfLine();
    var
        SaleLine: Record "Sales Line";
    begin
        TotalQuantity := 0;
        NumberOfline := 0;
        SaleLine.Reset();
        SaleLine.CopyFilters(Rec);
        SaleLine.CalcSums(Quantity);
        TotalQuantity := SaleLine.Quantity;
        NumberOfline := SaleLine.Count;
    end;
    //End Add Total Quantity and Number Of Line    
}
