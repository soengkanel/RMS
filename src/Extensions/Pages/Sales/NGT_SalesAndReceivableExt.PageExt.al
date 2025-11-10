pageextension 50185 NGT_SalesAndReceivableExt extends "Sales & Receivables Setup"
{
    layout
    {
        addafter(General)
        {
            group("Tax Stamp")
            {
                field("Tax Stamp Credit"; rec."Tax Stamp Credit")
                {
                    ApplicationArea = all;
                }
                field("Tax Stamp Debit"; rec."Tax Stamp Debit")
                {
                    ApplicationArea = all;
                }
                field("Tax stamp Per CASE"; rec."Tax stamp Per CASE")
                {
                    ApplicationArea = all;
                }
                field("Tax stamp Per CNT"; rec."Tax stamp Per CNT")
                {
                    ApplicationArea = all;
                }
                field("Tax stamp Per PK"; rec."Tax stamp Per PK")
                {
                    ApplicationArea = all;
                }
                field("Tax stamp Per TH"; rec."Tax stamp Per TH")
                {
                    ApplicationArea = all;
                }
            }

            group("Commercial Invoice&Credit Memo")
            {
                field("AWS Posted Invoice Nos."; rec."Posted Comm Invoice Nos.")
                {
                    ApplicationArea = all;
                }
                field("AWS Posted Credit Memo Nos."; rec."Posted Comm Credit Memo Nos.")
                {
                    ApplicationArea = all;
                }
                /*
                field("AWS Report ID"; rec."AWS Report ID")
                {
                    ApplicationArea = all;
                }
                field("AWS Report Caption"; rec."AWS Report Caption")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("AWS Custom Report Layout Code"; rec."AWS Custom Report Layout Code")
                {
                    ApplicationArea = all;
                }
                field("AWS Custom Report Description"; rec."AWS Custom Report Description")
                {
                    ApplicationArea = all;
                    Editable = false;
                }*/
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}