pageextension 50100 NGT_UserSetup extends "User Setup"
{
    layout
    {
        addafter("Allow Posting To")
        {
            field("Run PSI Report"; Rec."Run PSI Report")
            {
                ApplicationArea = all;
            }
        }
        addafter(PhoneNo)
        {
            field("PLTReportAccess"; Rec."PLT Report Access")
            {
                Caption = 'PLT Report Access';
                ApplicationArea = all;
            }
            field(WHTReportAccess; Rec."WHT Report Access")
            {
                Caption = 'WHT Report Access';
                ApplicationArea = all;
            }
        }
    }
}
