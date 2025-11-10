pageextension 50142 "NGt_ItemCard" extends "Item Card"
{
    layout
    {
        // Add changes to page layout here
        addafter("Posting Details")
        {
            field("WHT Product Posting Groups"; Rec."WHT Product Posting Group")
            {
                ApplicationArea = Basic, Suite;
                ToolTip = 'Specifies a WHT Product posting group.';

            }
            field("PLT Product Posting Groups"; Rec."PLT Product Posting Group")
            {
                ApplicationArea = Basic, Suite;
                ToolTip = 'Specify a PLT Product Posting Group';
            }
        }
    }
    var
        myInt: Integer;
}