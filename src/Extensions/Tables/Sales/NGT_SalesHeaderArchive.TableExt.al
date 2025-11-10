tableextension 50151 "SalesHeaderArchiveExt" extends "Sales Header Archive"
{
    fields
    {
        field(50100; "FOCCustomer"; Boolean)
        {
            Caption = 'FOC Customer';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
    trigger OnModify()
    var
        Customer: Record Customer;
    begin
        if not Customer.Get(Rec."Bill-to Customer No.") then
            Customer.Get(Rec."Sell-to Customer No.");
        // Update FOCCustomer field based on Customer table
        FOCCustomer := Customer."FOCCustomer";
    end;

    trigger OnInsert()
    var
        Customer: Record Customer;
    begin
        if Rec."Bill-to Customer No." <> '' then begin
            if not Customer.Get(Rec."Bill-to Customer No.") then
                Customer.Get(Rec."Sell-to Customer No.");
            // Update FOCCustomer field based on Customer table
            FOCCustomer := Customer."FOCCustomer";
        end;

    end;

    local procedure GetAvailableCreditLimitNoOpenSO(parCustomer: Record Customer; parAvailableCredit: Decimal): Decimal
    begin
        parCustomer.CalcFields("Outstanding Orders (LCY)", NG_OutstandingOrdersLCY);
        exit(parAvailableCredit + parCustomer."Outstanding Orders (LCY)" - parCustomer.NG_OutstandingOrdersLCY);
    end;
}