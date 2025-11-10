pageextension 50120 "NGTReservationEntry" extends "Reservation Entries"
{
    // Adding the "Unit Cost" field to the page
    layout
    {
        addlast(Control1)
        {
            field("UnitCost"; CalculateCostAmountActual(Rec))
            {
                ApplicationArea = All;
                Caption = 'Unit Cost';
                DecimalPlaces = 0 : 5;
                Description = 'Unit Cost';
                ToolTip = 'Displays the unit cost associated with this reservation.';
                Editable = true; // Set to true if you want this field to be editable
                trigger OnDrillDown()
                begin
                    LookupReservedFrom();
                end;
            }
        }
    }
    procedure CalculateCostAmountActual(var ReservEntry: Record "Reservation Entry"): Decimal
    var
        ValueEntry: Record "Value Entry";
        TotalCostAmount: Decimal;
        TotalQuantity: Decimal;
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        TotalCostAmount := 0;
        TotalQuantity := 0;
        if ReservEntry.Get(ReservEntry."Entry No.", true) then begin
            ValueEntry.SetRange("Item Ledger Entry No.", ReservEntry."Source Ref. No.");
            ItemLedgerEntry.Get(ReservEntry."Source Ref. No.");
            // Iterate through the filtered records and sum the "Cost Amount (Actual)"
            if ValueEntry.FindSet() then
                repeat
                    TotalCostAmount += ValueEntry."Cost Amount (Actual)";
                    TotalQuantity += ValueEntry."Item Ledger Entry Quantity";
                until ValueEntry.Next() = 0;
            if TotalQuantity > 0 then
                exit(TotalCostAmount / TotalQuantity)
            else
                exit(0)
        end;
    end;

    local procedure LookupReservedFrom()
    var
        ReservationEntry: Record "Reservation Entry";
    begin
        ReservationEntry.Get(Rec."Entry No.", true);
        LookupReserved(ReservationEntry);
    end;

}