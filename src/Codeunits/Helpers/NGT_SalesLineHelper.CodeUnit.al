codeunit 50100 "Sales Line Helper"
{
    procedure RecalculateSalesLine(var Rec: Record "Sales Line")
    var
        Currency: Record Currency;
        SalesHeader: Record "Sales Header";
        LineAmount: Decimal;
        UnitPriceExclVAT: Decimal;
        BaseAmount: Decimal;
    begin
        SalesHeader := GetSalesHeaderFromSalesLine(Rec);

        // Initialize Currency record
        if SalesHeader."Currency Code" <> '' then
            Currency.Get(SalesHeader."Currency Code")
        else
            Currency.InitRoundingPrecision();

        if SalesHeader."Prices Including VAT" then begin
            if Rec."FIFO Unit Cost" <> 0 then begin
                BaseAmount := Round(Rec."FIFO Unit Cost" * Rec.Quantity, Currency."Amount Rounding Precision");

                Rec."Amount Including VAT" := Round(BaseAmount * (1 + Rec."VAT %" / 100), Currency."Amount Rounding Precision");
                Rec."Line Amount" := Rec."Amount Including VAT";
                Rec."Amount" := BaseAmount;
                Rec."VAT Base Amount" := BaseAmount;
                //Message('1-RecalculateSalesLine - Prices Including VAT');
            end
            else begin
                if (1 + (Rec."VAT %" / 100)) <> 0 then begin
                    UnitPriceExclVAT := (Rec."Unit Price" / (1 + (Rec."VAT %" / 100)));
                    BaseAmount := Round(UnitPriceExclVAT * Rec.Quantity, Currency."Amount Rounding Precision");

                    Rec."Amount Including VAT" := Round(BaseAmount * (1 + Rec."VAT %" / 100), Currency."Amount Rounding Precision");
                    Rec."Line Amount" := Rec."Amount Including VAT";
                    Rec."Amount" := BaseAmount;
                    Rec."VAT Base Amount" := BaseAmount;
                end;
            end;

        end
        else begin
            if Rec."FIFO Unit Cost" <> 0 then begin
                BaseAmount := Round(Rec."FIFO Unit Cost" * Rec.Quantity, Currency."Amount Rounding Precision");

                Rec."Line Amount" := BaseAmount;
                Rec."Amount" := BaseAmount;
                Rec."VAT Base Amount" := BaseAmount;
                Rec."Amount Including VAT" := Round(BaseAmount * (1 + Rec."VAT %" / 100), Currency."Amount Rounding Precision");
                //Message('2-RecalculateSalesLine - Not Prices Including VAT');
            end

        end;

    end;

    procedure GetSalesHeaderFromSalesLine(var Rec: Record "Sales Line"): Record "Sales Header"
    var
        SalesHeader: Record "Sales Header";
    begin
        if SalesHeader.Get(Rec."Document Type", Rec."Document No.") then
            exit(SalesHeader)
        else
            Error('Sales Header not found for Document Type: %1 and Document No.: %2',
                  Rec."Document Type", Rec."Document No.");
    end;


    procedure GetFIFOUnitCost(var SalesLine: Record "Sales Line"): Decimal
    var
        ReservEntry: Record "Reservation Entry";
        ReservEntry2: Record "Reservation Entry";
        ValueEntry: Record "Value Entry";
        TotalCostAmount: Decimal;
        TotalQuantity: Decimal;
        ItemLedgetEntry: Record "Item Ledger Entry";
        FIFOUnitCost: Decimal;
    begin
        TotalCostAmount := 0;
        TotalQuantity := 0;
        ReservEntry.Reset();

        ReservEntry.SetRange("Source ID", SalesLine."Document No.");
        ReservEntry.SetRange("Source Ref. No.", SalesLine."Line No.");
        ReservEntry.SetRange("Source Type", 37);
        ReservEntry.SetRange("Source Subtype", 1);
        ReservEntry.SetRange("Item No.", SalesLine."No.");
        ReservEntry.SetRange("Reservation Status", ReservEntry."Reservation Status"::Reservation);

        if ReservEntry.FindFirst() then begin
            ReservEntry2.Get(ReservEntry."Entry No.", true);
            ValueEntry.SetRange("Item Ledger Entry No.", ReservEntry2."Source Ref. No.");

            if ItemLedgetEntry.Get(ReservEntry2."Source Ref. No.") then begin
                if SalesLine.Quantity * SalesLine."Qty. per Unit of Measure" > ItemLedgetEntry."Remaining Quantity" then begin
                    // Show a dialog and exit if the condition is true
                    Message('FIFO available quantity %1 is less than the requested quantity %2, please kindly adjust the requested quantity.', Format(ItemLedgetEntry."Remaining Quantity"), Format(SalesLine.Quantity * SalesLine."Qty. per Unit of Measure"));
                end;
            end;

            if ValueEntry.FindSet() then
                repeat
                    TotalCostAmount += ValueEntry."Cost Amount (Actual)";
                    TotalQuantity += ValueEntry."Item Ledger Entry Quantity";
                until ValueEntry.Next() = 0;
            if TotalQuantity > 0 then
                exit(TotalCostAmount / TotalQuantity)
            else
                exit(0)
            // end;
        end;
    end;

}