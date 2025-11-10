//Cloud logic Clone

codeunit 50140 "CambodianTaxEventMgmt"
{
    Permissions =
        TableData "Sales Invoice Line" = rimd,
        TableData "Sales Cr.Memo Line" = rimd,
        tabledata "Sales Invoice Header" = rimd,
        tabledata "Sales Cr.Memo Header" = rimd,
        TableData "Return Receipt Line" = rimd;

    EventSubscriberInstance = StaticAutomatic;
    #region PLT/PTOI
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterPostGLAndCustomer', '', false, false)]
    local procedure OnAfterPostGLAndCustomer(
        var SalesHeader: Record "Sales Header";
        var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        TotalSalesLine: Record "Sales Line";
        TotalSalesLineLCY: Record "Sales Line";
        CommitIsSuppressed: Boolean;
        WhseShptHeader: Record "Warehouse Shipment Header";
        WhseShip: Boolean;
        var TempWhseShptHeader: Record "Warehouse Shipment Header";
        var SalesInvHeader: Record "Sales Invoice Header";
        var SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        var CustLedgEntry: Record "Cust. Ledger Entry";
        var SrcCode: Code[10];
        GenJnlLineDocNo: Code[20];
        GenJnlLineExtDocNo: Code[35];
        var GenJnlLineDocType: Enum "Gen. Journal Document Type";
        PreviewMode: Boolean;
        DropShipOrder: Boolean)
    var
        GenLedSetup: Record "General Ledger Setup";
        SalesLine: Record "Sales Line";
        Item: Record Item;
        Customer: Record Customer;
        PLTPostingSetup: Record "PLT Posting Setup";
        PTOIPostingSetup: Record "Profit Tax Setup";
        FOCAmount: Decimal;
        TotalAmountInclPLTExclVAT: Decimal;
        Utility: Codeunit "Utility";
    begin
        //Message('SalesHeader."Document Type = %1', SalesHeader."Document Type");
        // Load General Ledger Setup
        if GenJnlLineDocNo = '' then
            if TempWhseShptHeader."No." <> '' then
                GenJnlLineDocNo := TempWhseShptHeader."No."
            else
                if SalesCrMemoHeader."No." <> '' then
                    GenJnlLineDocNo := SalesCrMemoHeader."No.";

        GenLedSetup.Get();
        // Handle different document types
        if SalesHeader."Document Type" in [SalesHeader."Document Type"::Order, SalesHeader."Document Type"::"Return Order", SalesHeader."Document Type"::"Credit Memo", SalesHeader."Document Type"::"Invoice"] then
            Utility.ProcessGLPosting(SalesHeader, GenJnlPostLine, GenJnlLineDocNo, GenLedSetup)
    end;
    #endregion PLT/PTOI
    #region FOC VAT
    /* BUSINESS FLOW
    NGD Sales & Sales Return Process Flow in Business Central
    1. Sales Order Process
        Sales Order → Ship → Posted Sales Shipment (no need FIFO Unit Cost)
        Invoice → Posted Sales Invoice (Need FIFO Unit Cost)
        (If invoicing directly, shipment and invoice are posted together.)

    2. Sales Return Order Process
        Sales Return Order → Get Posted Document Lines to Reverse (Filters from Posted Sales Invoice)
        Post Receive → Posted Sales Return Receipt (No need FIFO Unit Cost)
        Post Invoice → Posted Sales Credit Memo (Need FIFO Unit Cost)
    */
    // Exececute Order = 1
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeCalcVATBaseAmount', '', true, true)]
    local procedure OnBeforeCalcVATBaseAmount(SalesHeader: Record "Sales Header"; var SalesLine: Record "Sales Line"; var IsHandled: Boolean)
    var
        VATAmount: Decimal;
        VATPercentage: Decimal;
        BaseAmount: Decimal;
        VATPostingSetup: Record "VAT Posting Setup";
        Item: Record Item;
        Currency: Record Currency;
        SalesLineHelper: Codeunit "Sales Line Helper";
    begin
        //Message('debug 1');
        if SalesHeader.FOCCustomer then begin
            if SalesHeader."Document Type" in [SalesHeader."Document Type"::Order, SalesHeader."Document Type"::Invoice, SalesHeader."Document Type"::"Return Order",
             SalesHeader."Document Type"::"Credit Memo"] then begin
                if VATPostingSetup.Get(SalesLine."VAT Bus. Posting Group", SalesLine."VAT Prod. Posting Group") then
                    VATPercentage := VATPostingSetup."VAT %";
                SalesLine."VAT Base Amount" := Round(SalesLine."FIFO Unit Cost" * SalesLine.Quantity, Currency."Amount Rounding Precision");
                SalesLine."Amount" := Round(SalesLine."FIFO Unit Cost" * SalesLine.Quantity, Currency."Amount Rounding Precision");
                SalesLine."Amount Including VAT" := Round(SalesLine."VAT Base Amount" + (SalesLine."VAT Base Amount" * SalesLine."VAT %" / 100), Currency."Amount Rounding Precision");
                if SalesHeader."Prices Including VAT" then
                    SalesLine."Line Amount" := SalesLine."Amount Including VAT" + SalesLine."Inv. Discount Amount"
                else
                    SalesLine."Line Amount" := SalesLine.Amount + SalesLine."Inv. Discount Amount";
                // Set IsHandled to true to prevent default VAT calculation (optional, currently commented out)
                //IsHandled := true;
                SalesLineHelper.RecalculateSalesLine(SalesLine);
            end;
        end
    end;

    // //  Exececute Order2
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Totals", 'OnAfterCalculateSalesSubPageTotals', '', false, false)]
    // local procedure OnAfterCalculateSalesSubPageTotals(var TotalSalesHeader: Record "Sales Header"; var TotalSalesLine: Record "Sales Line"; var VATAmount: Decimal; var InvoiceDiscountAmount: Decimal; var InvoiceDiscountPct: Decimal; var TotalSalesLine2: Record "Sales Line")
    // var
    //     SalesLineHelper: Codeunit "Sales Line Helper";
    //     VATPostingSetup: Record "VAT Posting Setup";
    // begin
    //     // Message('debug2');
    //     if TotalSalesHeader.FOCCustomer then begin
    //         if TotalSalesLine2.Amount = TotalSalesline2."Line Amount" then begin
    //             VATAmount := TotalSalesLine2.Amount * 10 / 100;
    //         end else begin
    //             VATAmount := TotalSalesLine2."Line Amount" * 10 / 100;
    //             TotalSalesLine2.Amount := TotalSalesline2."Line Amount" - VATAmount;
    //         end;
    //     end
    // end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnUpdateAmountsOnAfterCalcLineAmount', '', true, true)]
    local procedure OnUpdateAmountsOnAfterCalcLineAmount(var SalesLine: Record "Sales Line"; var LineAmount: Decimal)
    var
        SalesLineHelper: Codeunit "Sales Line Helper";
        SalesHeader: Record "Sales Header";
    begin
        //Message('debug3');
        SalesHeader := SalesLineHelper.GetSalesHeaderFromSalesLine(SalesLine);
        if SalesHeader.FOCCustomer then begin
            SalesLineHelper.RecalculateSalesLine(SalesLine);
            LineAmount := SalesLine."Line Amount";
        end
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnValidatePricesIncludingVATOnBeforeSalesLineModify', '', true, true)]
    local procedure OnValidatePricesIncludingVATOnBeforeSalesLineModify(var SalesHeader: Record "Sales Header"; var SalesLine: Record "Sales Line"; Currency: Record Currency; RecalculatePrice: Boolean)
    var
        SalesLineHelper: Codeunit "Sales Line Helper";
        LineAmount: Decimal;
        VATAmount: Decimal;
    begin
        if SalesHeader.FOCCustomer then begin
            if SalesHeader."Prices Including VAT" then begin
                VATAmount := Round(SalesLine."FIFO Unit Cost" * SalesLine.Quantity * SalesLine."Qty. per Unit of Measure", Currency."Amount Rounding Precision") * SalesLine."VAT %" / 100;

                SalesLine."Line Amount" := Round(SalesLine."FIFO Unit Cost" * SalesLine.Quantity, Currency."Amount Rounding Precision") + VATAmount;
                SalesLine."Amount Including VAT" := Round(SalesLine."FIFO Unit Cost" * SalesLine.Quantity, Currency."Amount Rounding Precision") + VATAmount;
                SalesLine.Amount := Round(SalesLine.Amount, Currency."Amount Rounding Precision");
                //Message('debug4-> Prices Including VAT');

            end else begin
                LineAmount := (SalesLine."FIFO Unit Cost" * SalesLine.Quantity);

                SalesLine."Line Amount" := Round(LineAmount, Currency."Amount Rounding Precision");
                SalesLine."Amount Including VAT" := Round(LineAmount + LineAmount * SalesLine."VAT %" / 100, Currency."Amount Rounding Precision");
                SalesLine.Amount := Round(LineAmount, Currency."Amount Rounding Precision");
                //Message('debug4-> NOT Prices Including VAT');
            end;
        end
    end;




    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforeInsertVATEntry', '', true, true)]
    local procedure OnBeforeInsertVATEntry(var VATEntry: Record "VAT Entry"; GenJournalLine: Record "Gen. Journal Line"; var NextVATEntryNo: Integer; var TempGLEntryVATEntryLink: Record "G/L Entry - VAT Entry Link" temporary; var TempGLEntryBuf: Record "G/L Entry" temporary; GLRegister: Record "G/L Register")
    var
        Currency: Record Currency;
    begin
        //Message('debug5');
        if VATEntry."Gen. Bus. Posting Group" in ['FOC CUSTOMER', 'FOC CUSTOMER-IMPORT'] then begin
            GenJournalLine."VAT Amount" := Round(Abs(GenJournalLine.Amount) * GenJournalLine."VAT %" / 100, Currency."Amount Rounding Precision");

            VATEntry."Amount" := Round(GenJournalLine."VAT Amount", Currency."Amount Rounding Precision");
            VATEntry.Base := Round(GenJournalLine.Amount, Currency."Amount Rounding Precision");

            TempGLEntryBuf.Amount := Round(GenJournalLine.Amount, Currency."Amount Rounding Precision");
            TempGLEntryBuf."VAT Amount" := Round(GenJournalLine."VAT Amount", Currency."Amount Rounding Precision");

            GenJournalLine."Source Curr. VAT Base Amount" := Round(VATEntry.Base, Currency."Amount Rounding Precision");
            GenJournalLine."Source Curr. VAT Amount" := Round(VATEntry."Amount", Currency."Amount Rounding Precision");
            GenJournalLine."VAT Base Amount (LCY)" := Round(VATEntry.Base, Currency."Amount Rounding Precision");
            GenJournalLine."VAT Amount (LCY)" := Round(VATEntry."Amount", Currency."Amount Rounding Precision");
        end
    end;

    [EventSubscriber(ObjectType::Page, Page::"Sales Order Subform", 'OnAfterQuantityOnAfterValidate', '', false, false)]
    local procedure OnAfterQuantityOnAfterValidate(var SalesLine: Record "Sales Line"; xSalesLine: Record "Sales Line")
    var
        SalesLineHelper: Codeunit "Sales Line Helper";
        SalesHeader: Record "Sales Header";
        FIFOAvailableQuantity: Decimal;
    begin
        //Message('debug6');
        SalesHeader := SalesLineHelper.GetSalesHeaderFromSalesLine(SalesLine);
        if SalesHeader.FOCCustomer then begin
            FIFOAvailableQuantity := SalesLineHelper.GetFIFOUnitCost(SalesLine) * SalesLine."Qty. per Unit of Measure";
            SalesLine."FIFO Unit Cost" := FIFOAvailableQuantity;
            SalesLineHelper.RecalculateSalesLine(SalesLine);
        end;
        SalesLine.Modify()
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterValidateEvent', 'Unit of Measure Code', true, true)]
    local procedure OnAfterValidateUnitOfMeasureCode(var Rec: Record "Sales Line")
    var
        SalesLineHelper: Codeunit "Sales Line Helper";
        SalesHeader: Record "Sales Header";
        ReservationEngineMgt: Codeunit "Reservation Engine Mgt.";
        ReservEntry: Record "Reservation Entry";
    begin
        //Message('debug 7');
        SalesHeader := SalesLineHelper.GetSalesHeaderFromSalesLine(Rec);
        if SalesHeader.FOCCustomer then begin
            // Recalculate the sales line after reservation cancellation
            SalesLineHelper.RecalculateSalesLine(Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ArchiveManagement, 'OnAfterStoreSalesLineArchive', '', true, true)]
    local procedure OnAfterStoreSalesLineArchive(var SalesHeader: Record "Sales Header";
     var SalesLine: Record "Sales Line";
     var SalesHeaderArchive: Record "Sales Header Archive";
     var SalesLineArchive: Record "Sales Line Archive")
    begin
        if SalesHeader.FOCCustomer then begin
            // Copy FIFO Unit Cost from Sales Line to Sales Line Archive
            SalesLineArchive."FIFO Unit Cost" := SalesLine."FIFO Unit Cost";
        end;
        SalesLineArchive.Comment := SalesLine."Comment";
        SalesLineArchive.Modify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Invoice Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertSalesInvoiceHeader(var Rec: Record "Sales Invoice Header"; RunTrigger: Boolean)
    var
        SalesHeader: Record "Sales Header";
    begin
        // Check if the Sales Invoice Header is created from a Sales Order
        if SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Order No.") then begin
            if SalesHeader.FOCCustomer then begin
                // Copy the FOCCustomer field from the Sales Header to the Sales Invoice Header
                Rec.FOCCustomer := SalesHeader.FOCCustomer;
                Rec.Modify();
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterSalesCrMemoHeaderInsert', '', false, false)]
    local procedure OnAfterSalesCrMemoHeaderInsert(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; WhseShip: Boolean; WhseReceive: Boolean; var TempWhseShptHeader: Record "Warehouse Shipment Header"; var TempWhseRcptHeader: Record "Warehouse Receipt Header")
    begin
        // Check if FOCCustomer is true before copying
        if SalesHeader.FOCCustomer then begin
            SalesCrMemoHeader.FOCCustomer := SalesHeader.FOCCustomer;
            SalesCrMemoHeader.Modify(); // Use 'true' to execute any related triggers
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterInsertInvoiceHeader', '', false, false)]
    local procedure OnAfterInsertInvoiceHeader(var SalesHeader: Record "Sales Header"; var SalesInvHeader: Record "Sales Invoice Header")
    begin
        if SalesHeader.FOCCustomer then begin
            SalesInvHeader."FOCCustomer" := SalesHeader."FOCCustomer";
            SalesInvHeader.Modify();
        end

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterInsertPostedHeaders', '', false, false)]
    local procedure OnAfterInsertPostedHeaders(var SalesHeader: Record "Sales Header"; var SalesShipmentHeader: Record "Sales Shipment Header"; var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHdr: Record "Sales Cr.Memo Header"; var ReceiptHeader: Record "Return Receipt Header")
    begin
        if SalesHeader.FOCCustomer then begin
            if SalesShipmentHeader."FOCCustomer" then begin
                SalesShipmentHeader."FOCCustomer" := SalesHeader."FOCCustomer";
                SalesShipmentHeader.Modify();
            end;

            if SalesInvoiceHeader."FOCCustomer" then begin
                SalesInvoiceHeader."FOCCustomer" := SalesHeader."FOCCustomer";
                SalesInvoiceHeader.Modify();
            end;

            if SalesCrMemoHdr."FOCCustomer" then begin
                SalesCrMemoHdr."FOCCustomer" := SalesHeader."FOCCustomer";
                SalesCrMemoHdr.Modify();
            end;

            if ReceiptHeader."FOCCustomer" then begin
                ReceiptHeader."FOCCustomer" := SalesHeader."FOCCustomer";
                ReceiptHeader.Modify();
            end;

        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterSalesInvLineInsert', '', true, true)]
    local procedure OnAfterSalesInvLineInsert(var SalesInvLine: Record "Sales Invoice Line"; SalesInvHeader: Record "Sales Invoice Header"; SalesLine: Record "Sales Line"; ItemLedgShptEntryNo: Integer; WhseShip: Boolean; WhseReceive: Boolean; CommitIsSuppressed: Boolean; var SalesHeader: Record "Sales Header"; var TempItemChargeAssgntSales: Record "Item Charge Assignment (Sales)" temporary; var TempWhseShptHeader: Record "Warehouse Shipment Header" temporary; var TempWhseRcptHeader: Record "Warehouse Receipt Header" temporary; PreviewMode: Boolean)

    begin
        if SalesHeader.FOCCustomer then begin
            // Copy FIFO Unit Cost from Sales Line to Sales Invoice Line
            //Message('OnAfterSalesInvLineInsert =%1', SalesLine."FIFO Unit Cost");
            SalesInvLine."FIFO Unit Cost" := SalesLine."FIFO Unit Cost";
        end;
        SalesInvLine.Comment := SalesLine.Comment;
        SalesInvLine.Modify();

    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Copy Document Mgt.", 'OnAfterCopySalesInvLine', '', true, true)]
    local procedure OnAfterCopySalesInvLine(var TempDocSalesLine: Record "Sales Line" temporary; var ToSalesHeader: Record "Sales Header"; var FromSalesLineBuf: Record "Sales Line"; var FromSalesInvLine: Record "Sales Invoice Line")
    begin
        if ToSalesHeader.FOCCustomer then begin
            //Message('FromSalesInvLine = %1,FromSalesLineBuf= %2', FromSalesInvLine."FIFO Unit Cost", FromSalesLineBuf."FIFO Unit Cost");
            if FromSalesInvLine."FIFO Unit Cost" <> 0 then begin
                FromSalesLineBuf."FIFO Unit Cost" := FromSalesInvLine."FIFO Unit Cost";
                TempDocSalesLine."FIFO Unit Cost" := FromSalesInvLine."FIFO Unit Cost";
            end;

        end;

        FromSalesLineBuf."Comment" := FromSalesInvLine."Comment";
        TempDocSalesLine."Comment" := FromSalesInvLine."Comment";

        FromSalesLineBuf.Modify();
        TempDocSalesLine.Modify();
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterReturnRcptLineInsert', '', true, true)]
    local procedure OnAfterReturnRcptLineInsert(var ReturnRcptLine: Record "Return Receipt Line"; ReturnRcptHeader: Record "Return Receipt Header"; SalesLine: Record "Sales Line"; ItemShptLedEntryNo: Integer; WhseShip: Boolean; WhseReceive: Boolean; CommitIsSuppressed: Boolean; SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var TempWhseShptHeader: Record "Warehouse Shipment Header" temporary; var TempWhseRcptHeader: Record "Warehouse Receipt Header" temporary; var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader.FOCCustomer then begin
            // Message('Sales Return Order  FIFO Unit Cost =%1 has been posted as received.', ReturnRcptLine."FIFO Unit Cost");

            ReturnRcptLine."FIFO Unit Cost" := SalesLine."FIFO Unit Cost";
        end;

        ReturnRcptLine.Comment := SalesLine.Comment;

        ReturnRcptLine.Modify();

    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterSalesCrMemoLineInsert', '', true, true)]
    local procedure OnAfterSalesCrMemoLineInsert(var SalesCrMemoLine: Record "Sales Cr.Memo Line"; SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var SalesHeader: Record "Sales Header"; SalesLine: Record "Sales Line"; var TempItemChargeAssgntSales: Record "Item Charge Assignment (Sales)" temporary; CommitIsSuppressed: Boolean; WhseShip: Boolean; WhseReceive: Boolean; var TempWhseShptHeader: Record "Warehouse Shipment Header" temporary; var TempWhseRcptHeader: Record "Warehouse Receipt Header" temporary)
    begin
        if SalesHeader.FOCCustomer then begin
            //Message('SalesCrMemoLine FIFO Unit Cost=%1.', SalesCrMemoLine."FIFO Unit Cost");

            SalesCrMemoLine."FIFO Unit Cost" := SalesLine."FIFO Unit Cost";
        end;
        SalesCrMemoLine.Comment := SalesLine.Comment;
        SalesCrMemoLine.Modify();
    end;


    //recalculate the amount for invenory and cogs when posting to GL Entry line by line when posting preview
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostItemLine', '', true, true)]
    local procedure OnBeforePostItemLine(
        SalesHeader: Record "Sales Header";
        var SalesLine: Record "Sales Line";
        var IsHandled: Boolean;
        var TempSalesLineGlobal: Record "Sales Line" temporary;
        var TempDropShptPostBuffer: Record "Drop Shpt. Post. Buffer" temporary;
        var RemQtyToBeInvoiced: Decimal;
        var RemQtyToBeInvoicedBase: Decimal;
        var ItemJnlPostLine: Codeunit "Item Jnl.-Post Line"
        )
    var
        Currency: Record Currency;
        VATAmount: Decimal;
    begin
        if SalesHeader.FOCCustomer then begin
            if SalesLine.Type = SalesLine.Type::Item then begin
                VATAmount := SalesLine."FIFO Unit Cost" * SalesLine."VAT %" / 100;
                SalesLine."Unit Cost (LCY)" := SalesLine."FIFO Unit Cost";
            end;
        end;

    end;

    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforePostInventoryToGL', '', true, true)]
    // local procedure OnBeforePostInventoryToGL(var ValueEntry: Record "Value Entry"; var IsHandled: Boolean; var ItemJnlLine: Record "Item Journal Line"; PostToGL: Boolean; CalledFromAdjustment: Boolean)
    // var
    //     SalesLine: Record "Sales Line";
    // begin
    //     //Message('debug 2');
    //     if ValueEntry."Source Posting Group" in ['FOC', 'FOC IMPORT'] then begin
    //         if ValueEntry."Item Ledger Entry Type" = ValueEntry."Item Ledger Entry Type"::Sale
    //          then begin
    //             //Message('debug 3');
    //             //Override when posting to Invoice
    //             if ValueEntry."Cost Amount (Expected)" <> 0 then begin
    //                 // Override the FIFO Cost before posting the Value Entry
    //                 ValueEntry."Cost Amount (Actual)" := -1 * ValueEntry."Cost Amount (Expected)";
    //             end;
    //         end
    //     end;
    // end;

    #endregion FOC VAT
    var
        TempGenJnlLine: Record "Gen. Journal Line";
}