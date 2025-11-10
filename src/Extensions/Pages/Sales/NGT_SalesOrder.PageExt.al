pageextension 50104 "NGT_SalesOrder" extends "Sales Order"
{
    layout
    {
        addbefore("Sell-to Customer No.")
        {
            field(FOCCustomer; Rec."FOCCustomer")
            {
                Caption = 'FOC Customer';
                ShowMandatory = true;
                Style = Strong;
                ApplicationArea = All;
                Importance = Promoted;
                Visible = true;
                Editable = false;
            }
        }
        addafter("Sell-to Customer Name")
        {
            field(NameKH; Rec.NameKH)
            {
                ApplicationArea = All;
            }
        }
        addbefore("Sell-to Address")
        {
            field(AddressKH; Rec.AddressKH)
            {
                ApplicationArea = All;
            }
        }
        // Add changes to page layout here
        modify("Promised Delivery Date")
        {
            ShowMandatory = true;
            Style = Strong;
            Importance = Promoted;
            Visible = true;

            trigger OnAfterValidate()
            var
                paymentTerm: Record "Payment Terms";
            begin
                Rec.TestField("Promised Delivery Date");
                //setting shipment date to be equal to Promised Delivery Date
                Rec."Shipment Date" := Rec."Promised Delivery Date";
                //setting due date to be equal to promised delivery date + payment term
                if (Format(Rec."Payment Terms Code") <> '') then begin
                    paymentTerm.Get(Rec."Payment Terms Code");
                    //Message(Format(paymentTerm."Due Date Calculation"));
                    Rec."Due Date" := CalcDate(Format('<' + Format(paymentTerm."Due Date Calculation") + '>'), Rec."Promised Delivery Date");
                end
                else
                    Error('Please Input Payment Terms Code');
            end;
        }
        modify("Requested Delivery Date")
        {
            ShowMandatory = true;
            Style = Strong;
            Importance = Promoted;
            Visible = true;
        }
        modify("Shipment Date")
        {
            Editable = false;
        }
        modify("Your Reference")
        {
            Caption = 'Customer PO No.';
        }
        moveafter("Promised Delivery Date"; "Posting Date")
        moveafter("Posting Date"; "Document Date")
    }
    actions
    {
        modify(Release)
        {
            Visible = False;
        }
        modify(SendApprovalRequest)
        {
            Visible = false;
        }
        addafter(SendApprovalRequest)
        {
            action(ReleaseApproval)
            {
                ApplicationArea = Suite;
                Caption = 'Send Approval Request New';
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = Category9;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Customer: Record Customer;
                    ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                begin
                    if not Customer.Get(Rec."Bill-to Customer No.") then Customer.Get(Rec."Sell-to Customer No.");
                    Rec.CalcFields("Amount Including VAT");
                    IF Rec."Amount Including VAT" < GetAvailableCreditLimitNoOpenSO(Customer, Rec.CheckAvailableCreditLimit()) then begin
                        Rec.Status := Rec.Status::Released;
                        Rec.Modify();
                    end
                    else begin
                        Rec.NG_ForSalesApproval := true;
                        Rec.Modify();
                        if ApprovalsMgmt.CheckSalesApprovalPossible(Rec) then ApprovalsMgmt.OnSendSalesDocForApproval(Rec);
                    end;
                end;
            }
        }
    }

    local procedure GetAvailableCreditLimitNoOpenSO(parCustomer: Record Customer; parAvailableCredit: Decimal): Decimal
    begin
        parCustomer.CalcFields("Outstanding Orders (LCY)", NG_OutstandingOrdersLCY);
        exit(parAvailableCredit + parCustomer."Outstanding Orders (LCY)" - parCustomer.NG_OutstandingOrdersLCY);
    end;
}