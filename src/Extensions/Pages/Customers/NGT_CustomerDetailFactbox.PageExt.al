pageextension 50173 "NGT_CustomerDetailFactbox" extends "Customer Details FactBox"
{
    layout
    {
        addafter(AvailableCreditLCY)
        {
            field(NG_AvailableCreditLCY; Rec.CalcAvailableCreditNoOpenSO)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Available Credit (No Open SO)';
                ToolTip = 'Specifies a customer''s available credit. If the available credit is 0 and the customer''s credit limit is also 0, then the customer has unlimited credit because no credit limit has been defined.';

                trigger OnDrillDown()
                begin
                    PAGE.Run(PAGE::"Available Credit", Rec);
                end;
            }
        }
        modify(AvailableCreditLCY)
        {
            Visible = false;
        }
    }
}
