codeunit 50161 "GenJournalLineSubscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnLookupAppliestoDocNoOnAfterSetJournalLineFieldsFromApplication', '', true, true)]
    local procedure OnLookupAppliestoDocNoOnAfterSetJournalLineFieldsFromApplication(var GenJournalLine: Record "Gen. Journal Line")
    var
        PostedSalesInvHeader: Record "Sales Invoice Header";       // For Posted Sales Invoice Header
        PostedSalesInvLine: Record "Sales Invoice Line";           // For Posted Sales Invoice Lines
        PostedPurchInvHeader: Record "Purch. Inv. Header";         // For Posted Purchase Invoice Header
        PostedPurchInvLine: Record "Purch. Inv. Line";             // For Posted Purchase Invoice Lines
        TotalAmount: Decimal;                                      // To store the calculated total amount
                                                                   // For calculating total amounts
    begin
        TotalAmount := 0;

        // Check if Applies-to Doc. No. is set (non-empty)
        if GenJournalLine."Applies-to Doc. No." <> '' then begin
            // Check if it's a Posted Sales Invoice
            if PostedSalesInvHeader.Get(GenJournalLine."Applies-to Doc. No.") then begin
                // Loop through all Posted Sales Invoice lines and sum the "Amount Including VAT"
                PostedSalesInvLine.SetRange("Document No.", GenJournalLine."Applies-to Doc. No.");
                if PostedSalesInvLine.FindSet() then begin
                    repeat
                        TotalAmount += PostedSalesInvLine."Amount Including VAT";
                    until PostedSalesInvLine.Next = 0;
                end
            end
            // Check if it's a Posted Purchase Invoice
            else if PostedPurchInvHeader.Get(GenJournalLine."Applies-to Doc. No.") then begin
                // Filter Posted Purchase Invoice Lines by Document No.
                PostedPurchInvLine.SetRange("Document No.", GenJournalLine."Applies-to Doc. No.");
                if PostedPurchInvLine.FindSet() then begin
                    repeat
                        // Sum up the "Amount Including VAT" for all lines
                        TotalAmount += PostedPurchInvLine."Amount Including VAT";
                    until PostedPurchInvLine.Next() = 0;
                end
            end;
            // Set the calculated total amount to the OriginalAmount field
            GenJournalLine.OriginalAmount := TotalAmount;
            GenJournalLine.OriginalCurrency := PostedSalesInvHeader."Currency Code";
        end;
    end;
}
