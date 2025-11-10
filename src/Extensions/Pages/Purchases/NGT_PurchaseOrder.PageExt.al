pageextension 50143 "NGT_PurchaseOrder" extends "Purchase Order"
{
    layout
    {
        // Add changes to page layout here
        addafter("Buy-from Vendor Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
                Caption = 'Name (KH)';
                Description = 'Khmer Vendor Name';
                ToolTip = 'Specifies Khmer Vendor Name';
                Editable = true;
            }
        }
        addafter("Buy-from Address 2")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
                Caption = 'Address (KH)';
                Description = 'Khmer Vendor Address';
                ToolTip = 'Specifies Khmer Vendor Address';
                Editable = true;
            }
        }
        addafter("Promised Receipt Date")
        {
            field("Price Including WHT"; Rec."Price Including WHT")
            {
                ApplicationArea = All;
                Caption = 'Price Including WHT';
                Description = 'Price Including WHT';
                ToolTip = 'Specifies Price Including WHT';
                Visible = false;
            }
            field("WHT Business Posting Group"; Rec."WHT Business Posting Group")
            {
                ApplicationArea = All;
                Caption = 'WHT Business Posting Group';
                Description = 'WHT Business Posting Group';
                ToolTip = 'Specifies WHT Business Posting Group';
                Visible = false;
            }
        }
    }
    var
        PurchaseHeader: Record "Purchase Header";
        Vend: Record "Vendor";

    trigger OnAfterGetRecord()
    begin
        if PurchaseHeader.Get(Rec."Document Type", Rec."Document Type") then
            if PurchaseHeader."Buy-from Vendor No." = Vend."No." then
                Vend.Get(Rec."WHT Business Posting Group", Rec."WHT Business Posting Group");
        Rec."WHT Business Posting Group" := Vend."WHT Business Posting Group";
    end;

}