//Cloud logic Clone
page 50141 "WHT Product Posting Group"
{
    ApplicationArea = all;
    PageType = List;
    UsageCategory = Administration;
    Caption = 'WHT Product Posting Group';
    SourceTable = "WHT Product Posting Group";

    layout
    {
        area(content)
        {
            repeater(Control1500000)
            {
                field(Code; Rec.Code)
                {
                }
                field(Description; Rec.Description)
                {
                }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action("&Setup")
            {
                ApplicationArea = Basic, Suite;
                Caption = '&Setup';
                Image = Setup;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = Page "WHT Posting Setup";
                RunPageLink = "WHT Product Posting Group" = FIELD(Code);
                ToolTip = 'View or edit the withholding tax (WHT) posting setup information. This includes posting groups, revenue types, and accounts.';
            }
        }
    }
}