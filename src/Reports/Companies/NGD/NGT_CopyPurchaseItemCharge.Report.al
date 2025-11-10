report 50168 "NGT_Copy Purch Item Charge"
{
    DefaultLayout = RDLC;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Purchase Line"; "Purchase Line")
        {
            DataItemTableView = SORTING("Document Type", "Document No.");
            trigger OnAfterGetRecord()
            begin
                CreateNewPurchLine("Purchase Line");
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

                    field(NoOfNewRows; NoOfNewRows)
                    {
                        ApplicationArea = All;
                        Caption = 'No. of New Rows';
                        ToolTip = 'Specifies how many rows to create.';
                    }
                    field(ItemChargeCode; ItemCharge."No.")
                    {
                        ApplicationArea = All;
                        TableRelation = "Item Charge";
                        Caption = 'Item Charge No.';
                        ToolTip = 'Specifies the item charge No. to create.';
                    }
                    field(ItemChargeQty; ItemChargeQty)
                    {
                        ApplicationArea = All;
                        Caption = 'Quantity';
                        ToolTip = 'Specifies the quantity to create.';
                        DecimalPlaces = 0 : 2;
                    }
                    field(ItemChargeAmt; ItemChargeAmt)
                    {
                        ApplicationArea = All;
                        Caption = 'Amount';
                        ToolTip = 'Specifies the amount to create.';
                    }
                }
            }
        }
        actions
        {
        }
        trigger OnOpenPage()
        begin
            NoOfNewRows := 1;
        end;
    }
    labels
    {
        PostingDateCaption = 'Posting Date';
    }

    local procedure CreateNewPurchLine(FromPurchLine: Record "Purchase Line")
    var
        Purchline: Record "Purchase Line";
        FromItemChargeAssignmentPurch: Record "Item Charge Assignment (Purch)";
        ItemChargeAssignmentPurch: Record "Item Charge Assignment (Purch)";
        LineNo: Integer;
        i: Integer;
        AssignItemChargePurch: Codeunit "Item Charge Assgnt. (Purch.)";
    begin
        PurchLine.setrange("Document Type", FromPurchLine."Document Type");
        PurchLine.setrange("Document No.", FromPurchLine."Document No.");
        If PurchLine.findlast then
            LineNo := PurchLine."Line No."
        else
            Error('There is no line to copy.');


        FromItemChargeAssignmentPurch.Setrange("Document Type", FromPurchLine."Document Type");
        FromItemChargeAssignmentPurch.Setrange("Document No.", FromPurchLine."Document No.");
        FromItemChargeAssignmentPurch.Setrange("Document Line No.", FromPurchLine."Line No.");

        For i := 1 to NoOfNewRows do begin
            LineNo += 10000;

            clear(PurchLine);
            PurchLine.Validate("Document Type", FromPurchLine."Document Type");
            PurchLine.Validate("Document No.", FromPurchLine."Document No.");
            PurchLine.Validate("Line no.", LineNo);
            PurchLine.Insert(true);
            PurchLine.Validate("Type", FromPurchLine."Type");
            //PurchLine.Validate("No.", FromPurchLine."No.");
            PurchLine.Validate("No.", ItemCharge."No.");
            //PurchLine.Validate("Gen. Prod. Posting Group", FromPurchLine."Gen. Prod. Posting Group");
            //PurchLine.Validate("VAT Prod. Posting Group", FromPurchLine."VAT Prod. Posting Group");
            PurchLine.Validate("Description", FromPurchLine."Description");
            //PurchLine.Validate("Quantity", FromPurchLine."Quantity");
            PurchLine.Validate("Quantity", ItemChargeQty);
            //PurchLine.Validate("Direct Unit Cost", FromPurchLine."Direct Unit Cost");
            //PurchLine.Validate("Line Amount", FromPurchLine."Line Amount");
            If (ItemChargeQty <> 0) and (ItemChargeAmt <> 0) then
                PurchLine.Validate("Direct Unit Cost", ItemChargeAmt / ItemChargeQty);
            PurchLine.Validate("Line Amount", ItemChargeAmt);
            PurchLine.Validate("Dimension Set ID", FromPurchLine."Dimension Set ID");
            PurchLine.Modify(true);

            If FromItemChargeAssignmentPurch.find('-') then begin
                repeat
                    clear(ItemChargeAssignmentPurch);
                    ItemChargeAssignmentPurch := FromItemChargeAssignmentPurch;
                    ItemChargeAssignmentPurch.Validate("Document Line No.", PurchLine."Line No.");
                    ItemChargeAssignmentPurch.Validate("Item Charge No.", PurchLine."No.");
                    ItemChargeAssignmentPurch.Validate("Unit Cost", PurchLine."Direct Unit Cost");
                    ItemChargeAssignmentPurch."Qty. Assigned" := 0;
                    ItemChargeAssignmentPurch.Insert(true);
                until FromItemChargeAssignmentPurch.Next = 0;
                AssignItemChargePurch.AssignItemCharges(PurchLine, ItemChargeQty, ItemChargeAmt, ItemChargeQty, ItemChargeAmt, 'By Volume');
            end;

        end;
    end;


    var
        NoOfNewRows: Integer;
        ItemCharge: Record "Item Charge";
        ItemChargeQty: Decimal;
        ItemChargeAmt: Decimal;
}
