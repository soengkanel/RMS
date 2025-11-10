//this table us use by cloud logic
table 50139 UpdatePPI
{
    Caption = 'UpdatePostedPurchaseInvoice';

    fields
    {
        field(1; "Document No."; Code[50])
        {
            Caption = 'Document No.';
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(3; WHT_ProductPostingGroup; Code[50])
        {
            Caption = 'WHT_ProductPostingGroup';
        }
        field(4; WHT_BusinessPostingGroup; Code[50])
        {
            Caption = 'WHT_BusinessPostingGroup';
        }
        field(5; WHTEnable; Boolean)
        {
            Caption = 'WHTEnable';
        }
        field(6; WHTAmount; Decimal)
        {
            Caption = 'WHTAmount';
        }
        field(7; "WHTAmount(LCY)"; Decimal)
        {
            Caption = 'WHTAmount(LCY)';
        }
    }
    keys
    {
        key(PK; "Document No.", "Line No.")
        {
        }
    }
}