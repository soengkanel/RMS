tableextension 50103 "SalesHeader" extends "Sales Header"
{
    fields
    {
        field(50002; "NameKH"; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50003; "AddressKH"; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }
        field(50005; NG_ForSalesApproval; Boolean)
        {
            Caption = 'For Approval';
            DataClassification = CustomerContent;
        }
        field(50006; NG_OutstandingLimit; Decimal)
        {
            Caption = 'Outstanding';
            DataClassification = CustomerContent;
        }

        field(50009; FOCCustomer; Boolean)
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
        NameKH := Customer.NameKH;
        AddressKH := Customer.AddressKH;
        Rec.CalcFields("Amount Including VAT");
        IF Rec."Amount Including VAT" > GetAvailableCreditLimitNoOpenSO(Customer, Rec.CheckAvailableCreditLimit()) then NG_ForSalesApproval := True;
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
            NameKH := Customer.NameKH;
            AddressKH := Customer.AddressKH;
        end;

    end;

    local procedure GetAvailableCreditLimitNoOpenSO(parCustomer: Record Customer; parAvailableCredit: Decimal): Decimal
    begin
        parCustomer.CalcFields("Outstanding Orders (LCY)", NG_OutstandingOrdersLCY);
        exit(parAvailableCredit + parCustomer."Outstanding Orders (LCY)" - parCustomer.NG_OutstandingOrdersLCY);
    end;
}