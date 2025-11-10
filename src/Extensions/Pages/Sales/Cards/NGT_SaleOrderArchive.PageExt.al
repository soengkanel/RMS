pageextension 50151 "SalesOrderArchive" extends "Sales Order Archive"
{
    layout
    {
        addbefore("No.")
        {
            field(FOCCustomer; Rec."FOCCustomer")
            {
                Caption = 'FOC Customer';
                ShowMandatory = true;
                Style = Strong;
                ApplicationArea = All;
                Importance = Promoted;
                Visible = true;
            }
        }
    }
}
