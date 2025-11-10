pageextension 60151 NGT_SalesQuoteSubform extends "Sales Quote Subform"
{
    layout
    {
        addafter(Description)
        {
            field(Comment; Rec.Comment)
            {
                ApplicationArea = all;
                Editable = true;
            }
        }
    }
}