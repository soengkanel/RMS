//Cloud logic Clone
page 50148 UpdateGLEntries
{
    ApplicationArea = all;
    PageType = List;
    UsageCategory = Administration;
    Caption = 'UpdateGLEntries';
    SourceTable = UpdateGLEntries;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field(WHT_BusinessPostingGroup; Rec.WHT_BusinessPostingGroup)
                {
                }
                field(WHT_ProductPostingGroup; Rec.WHT_ProductPostingGroup)
                {
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Update)
            {
            }
        }
    }
}