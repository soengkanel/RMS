report 50164 "NGT_InventoryMovementReport"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    Caption = 'Inventory Movement Report';
    RDLCLayout = 'src/Reports/Companies/NGD/Layouts/RDLC/NGT_InventoryMovementReport.rdlc';

    dataset
    {
        dataitem(Item; Item)
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Date Filter", "Location Filter";

            column(ItemNo; Item."No.")
            {
            }
            column(ItemName; Item.Description)
            {
            }
            column(CaseUOM; ItemUOM.Code)
            {
            }
            column(FORMAT_TODAY_0_4_; FORMAT(TODAY, 0, 4))
            {
            }
            column(COMPANYNAME; COMPANYPROPERTY.DISPLAYNAME)
            {
            }
            column(GETFILTERS; GETFILTERS)
            {
            }
            column(OpeningQty; OpeningQty)
            {
            }
            column(Sales; Sales)
            {
            }
            column(WriteOff; WriteOff)
            {
            }
            column(TransferIn; TransferIn)
            {
            }
            column(TransferOut; TransferOut)
            {
            }
            column(Purchase; Purchase)
            {
            }
            column(EndingQty; EndingQty)
            {
            }
            trigger OnPreDataItem()
            begin
                StartDate := GETRANGEMIN("Date Filter");
                EndDate := GETRANGEMAX("Date Filter");
                IF Item.Getfilter("Location Filter") = '' then Error('Please input a Location.');
            end;

            trigger OnAfterGetRecord()
            var
                ValueEntry: Record "Value Entry";
                ItemLedgEntry: Record "Item Ledger Entry";
                GLEntry: Record "G/L Entry";
            begin
                OpeningQty := 0;
                //Assemption: only one location can be filtered
                Location.Get(Item.getfilter("Location Filter"));
                ItemUOM.SETRANGE("Item No.", "No.");
                ItemUOM.SETRANGE(Code, 'CASE');
                IF ItemUOM.Find('-') THEN
                    UnitCase := ItemUOM."Qty. per Unit of Measure"
                ELSE
                    UnitCase := 1;
                // Opening Qty    
                // Sum Entry Type = [Posting Date is equal the Starting Date -1D ] QTY for the selected Dated and Warehouse from Item Ledger Entries    
                IF StartDate > 0D THEN BEGIN
                    Clear(ValueEntry);
                    ValueEntry.SetCurrentKey("Item No.", "Posting Date", "Item Ledger Entry Type", "Entry Type", "Variance Type", "Item Charge No.", "Location Code", "Variant Code");
                    ValueEntry.Setrange("Item No.", "No.");
                    ValueEntry.setrange("Posting Date", 0D, CALCDATE('<-1D>', StartDate));
                    ValueEntry.setrange("Location Code", Location.Code);
                    ValueEntry.Calcsums("Invoiced Quantity");
                    OpeningQty := ValueEntry."Invoiced Quantity" / UnitCase;
                end;

                // Sales/ Sales Return
                // Sum Entry Type = Sales [ Sales Shipment - Sales Return Receipt + Sales Invoice - Sales Credit Memo] QTY for selected Date and Warehouse from Item Ledger Entries
                Sales := 0;
                SalesShipment := 0;
                SalesReturnReceipt := 0;
                SalesInvoice := 0;
                SalesCreditMemo := 0;
                // Sales Shipment
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Sale);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Sales Shipment");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                SalesShipment := ItemLedgEntry."Quantity" / UnitCase;
                // Sales Return Receipt
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Sale);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Sales Return Receipt");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                SalesReturnReceipt := ItemLedgEntry."Quantity" / UnitCase;
                // Sales Invoice
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Sale);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Sales Invoice");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                SalesInvoice := ItemLedgEntry."Quantity" / UnitCase;
                // Sales Credit Memo
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Sale);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Sales Credit Memo");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                SalesCreditMemo := ItemLedgEntry."Quantity" / UnitCase;
                // Calculate total Sales
                Sales := (SalesShipment + SalesReturnReceipt + SalesInvoice + SalesCreditMemo) * -1;

                // Purchase and Purchase Return
                //(Sum Entry Type = Purchase [Purchase Receipt - Purchase Return Shipment + Purchase Invoice] QTY for selected Date and Warehouse from Item Ledger Entries)
                Purchase := 0;
                PurchaseReceipt := 0;
                PurchaseReturnShipment := 0;
                PurchaseInvoice := 0;

                // Purchase Receipt
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Purchase);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Purchase Receipt");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                PurchaseReceipt := ItemLedgEntry."Quantity" / UnitCase;

                // Purchase Return Shipment
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Purchase);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Purchase Return Shipment");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                PurchaseReturnShipment := ItemLedgEntry."Quantity" / UnitCase;

                // Purchase Invoice
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Purchase);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Purchase Invoice");
                IF StartDate > 0D THEN
                    ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.CALCSUMS("Quantity");
                // Convert to cases
                PurchaseInvoice := ItemLedgEntry."Quantity" / UnitCase;
                Purchase := PurchaseReceipt + PurchaseReturnShipment + PurchaseInvoice;

                // Transfer In (Receipt)
                // Sum Entry Type = Entry Type = Transfer Receipt (QTY) + Positive Adjustment (QTY) with/without reason code and not equal (Write-Off from General Ledger Entries) from selected Warehouse from Item Ledger Entries
                // Sum Entry Type = Transfer Receipt (QTY)
                TransferReceipt := 0;
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Transfer);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Transfer Receipt");
                ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);

                IF ItemLedgEntry.FINDSET THEN
                    REPEAT
                        TransferReceipt += ItemLedgEntry.Quantity;
                    UNTIL ItemLedgEntry.NEXT = 0;

                // Convert to cases
                TransferReceipt := Abs(TransferReceipt / UnitCase);

                // Positive Adjustment (with/without reason code and not equal Write-Off)
                PositiveAdj := 0;
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::"Positive Adjmt.");
                ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);

                IF ItemLedgEntry.FINDSET THEN
                    REPEAT
                        // Check related Value Entry + G/L Entry
                        CLEAR(ValueEntry);
                        ValueEntry.SETRANGE("Item Ledger Entry No.", ItemLedgEntry."Entry No.");
                        IF ValueEntry.FINDFIRST THEN BEGIN
                            CLEAR(GLEntry);
                            GLEntry.SETRANGE("Document No.", ValueEntry."Document No.");
                            GLEntry.SETRANGE("Document Type", ValueEntry."Document Type");
                            // exclude if Reason Code = WRITE OFF
                            GLEntry.SETFILTER("Reason Code", '<>%1', 'WRITE OFF');

                            IF NOT GLEntry.ISEMPTY THEN
                                PositiveAdj += ItemLedgEntry.Quantity;
                        END;
                    UNTIL ItemLedgEntry.NEXT = 0;
                // Convert to cases
                PositiveAdj := Abs(PositiveAdj / UnitCase);

                // Final sum
                TransferIn := TransferReceipt + PositiveAdj;

                // Transfer Out (Shipment)
                // Sum Entry Type = Transfer Shipment (QTY) + Negative Adjustment (QTY) with/without reason code and not equal (Write-Off from General Ledger Entries) from selected Warehouse from Item Ledger Entries
                // Sum Entry Type = Transfer Shipment (QTY)
                TransferShipment := 0;
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::Transfer);
                ItemLedgEntry.SETRANGE("Document Type", ItemLedgEntry."Document Type"::"Transfer Shipment");
                ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);

                IF ItemLedgEntry.FINDSET THEN
                    REPEAT
                        TransferShipment += ItemLedgEntry.Quantity;
                    UNTIL ItemLedgEntry.NEXT = 0;
                // Convert to cases
                TransferShipment := Abs(TransferShipment / UnitCase);

                // Negative Adjustment (with/without reason code and not equal Write-Off)
                NegativeAdj := 0;
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Entry Type", ItemLedgEntry."Entry Type"::"Negative Adjmt.");
                ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);

                IF ItemLedgEntry.FINDSET THEN
                    REPEAT
                        // Check related Value Entry + G/L Entry
                        CLEAR(ValueEntry);
                        ValueEntry.SETRANGE("Item Ledger Entry No.", ItemLedgEntry."Entry No.");
                        IF ValueEntry.FINDFIRST THEN BEGIN
                            CLEAR(GLEntry);
                            GLEntry.SETRANGE("Document No.", ValueEntry."Document No.");
                            GLEntry.SETRANGE("Document Type", ValueEntry."Document Type");
                            // exclude if Reason Code = WRITE OFF
                            GLEntry.SETFILTER("Reason Code", '<>%1', 'WRITE OFF');

                            IF NOT GLEntry.ISEMPTY THEN
                                NegativeAdj += ItemLedgEntry.Quantity;
                        END;
                    UNTIL ItemLedgEntry.NEXT = 0;
                // Convert to cases
                NegativeAdj := Abs(NegativeAdj / UnitCase);


                // Final sum
                TransferOut := TransferShipment + NegativeAdj;

                // Write Off - all location the same
                // Sum Entry Type = [Negative Adjustment - Positive Adjustment] QTY with Reason  code (Write-Off from General Ledger Entries) for selected Warehouse from Item Ledger Entries
                WriteOff := 0;
                // Calculate Write-Off as (Negative Adjmt. - Positive Adjmt.)
                CLEAR(ItemLedgEntry);
                ItemLedgEntry.SETRANGE("Item No.", Item."No.");
                ItemLedgEntry.SETRANGE("Location Code", Location.Code);
                ItemLedgEntry.SETRANGE("Posting Date", StartDate, EndDate);
                ItemLedgEntry.SETFILTER("Entry Type", '%1|%2',
                    ItemLedgEntry."Entry Type"::"Negative Adjmt.",
                    ItemLedgEntry."Entry Type"::"Positive Adjmt.");

                // Loop through ILE instead of CALCSUMS, to join with Value Entry + G/L Entry
                IF ItemLedgEntry.FINDSET THEN
                    REPEAT
                        CLEAR(ValueEntry);
                        ValueEntry.SETRANGE("Item Ledger Entry No.", ItemLedgEntry."Entry No.");
                        IF ValueEntry.FINDFIRST THEN BEGIN
                            CLEAR(GLEntry);
                            GLEntry.SETRANGE("Document No.", ValueEntry."Document No.");
                            GLEntry.SETRANGE("Document Type", ValueEntry."Document Type");
                            // Optional: filter only Write-Off Reason Code
                            GLEntry.SETRANGE("Reason Code", 'WRITE OFF');
                            IF GLEntry.FINDFIRST THEN BEGIN
                                // Negative Adjustment adds, Positive subtracts
                                CASE ItemLedgEntry."Entry Type" OF
                                    ItemLedgEntry."Entry Type"::"Negative Adjmt.":
                                        WriteOff += ItemLedgEntry.Quantity;
                                    ItemLedgEntry."Entry Type"::"Positive Adjmt.":
                                        WriteOff -= ItemLedgEntry.Quantity;
                                END;
                            END;
                        END;
                    UNTIL ItemLedgEntry.NEXT = 0;
                // Convert to cases
                WriteOff := Abs(WriteOff / UnitCase);

                // Ending Balance = 1 + 2 - 3 - 4 + 5 - 6
                EndingQty := OpeningQty + Purchase - Sales - WriteOff + TransferIn - TransferOut;
            end;
        }
    }
    requestpage
    {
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
    var
        StartDate: Date;
        EndDate: Date;
        OpeningQty: Decimal;
        EndingQty: Decimal;
        ItemUOM: Record "Item Unit of Measure";
        UnitCase: Decimal;
        WriteOff: Decimal;
        Location: Record Location;
        TransferIn: Decimal;
        TransferOut: Decimal;
        PurchaseReceipt: Decimal;
        PurchaseReturnShipment: Decimal;
        PurchaseInvoice: Decimal;
        Purchase: Decimal;
        Sales: Decimal;
        SalesShipment: Decimal;
        SalesReturnReceipt: Decimal;
        SalesInvoice: Decimal;
        SalesCreditMemo: Decimal;
        PositiveAdj: Decimal;
        TransferReceipt: Decimal;
        TransferShipment: Decimal;
        NegativeAdj: Decimal;
}
