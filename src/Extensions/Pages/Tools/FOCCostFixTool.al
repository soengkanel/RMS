pageextension 50809 "Item Journal Ext" extends "Item Journal"
{
    actions
    {
        addlast(Processing)
        {
            action("Fix FOC Cost Amounts")
            {
                ApplicationArea = All;
                Caption = 'Patch FOC Value Entries';
                Image = Process;
                trigger OnAction()
                var
                    Patcher: Codeunit "Patch FOC ValueEntry Cost";
                begin
                    Patcher.RunPatch();
                end;
            }
        }
    }
}
