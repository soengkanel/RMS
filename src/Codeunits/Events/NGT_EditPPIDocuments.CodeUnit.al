codeunit 50139 NGT_EditPostedDocumentsHandler
{
    Permissions =
        TableData "Purch. Inv. Header" = rimd;

    [EventSubscriber(ObjectType::Page, Page::"Posted Purch. Invoice - Update", 'OnAfterRecordChanged', '', false, false)]
    local procedure OnAfterRecordChanged(var PurchInvHeader: Record "Purch. Inv. Header"; xPurchInvHeader: Record "Purch. Inv. Header"; var IsChanged: Boolean; xPurchInvHeaderGlobal: Record "Purch. Inv. Header");
    begin
        IsChanged := (PurchInvHeader."Vendor Invoice Date" <> xPurchInvHeaderGlobal."Vendor Invoice Date") or
                    (PurchInvHeader."Payment Date" <> xPurchInvHeaderGlobal."Payment Date");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch. Inv. Header - Edit", 'OnBeforePurchInvHeaderModify', '', false, false)]
    local procedure OnBeforePurchInvHeaderModify(var PurchInvHeader: Record "Purch. Inv. Header"; PurchInvHeaderRec: Record "Purch. Inv. Header");
    begin
        PurchInvHeader."Vendor Invoice Date" := PurchInvHeaderRec."Vendor Invoice Date";
        PurchInvHeader."Payment Date" := PurchInvHeaderRec."Payment Date";
    end;
}