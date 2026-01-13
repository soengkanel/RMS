/// <summary>
/// Extends G/L Budget Entry with Reason Code field.
/// Identifies if entry originated from Initial Import, Transfer, or Revision.
/// </summary>
tableextension 64401 NGT_GLBudgetEntryExt extends "G/L Budget Entry"
{
    fields
    {
        field(64020; "NGT Budget Reason Code"; Enum NGT_BudgetReasonCode)
        {
            Caption = 'Budget Reason Code';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "NGT Budget Reason Code" <> xRec."NGT Budget Reason Code" then
                    "NGT Reason Code Modified" := true;
            end;
        }
        field(64021; "NGT Reason Code Modified"; Boolean)
        {
            Caption = 'Reason Code Modified';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(64022; "NGT Source Document No."; Code[20])
        {
            Caption = 'Source Document No.';
            DataClassification = CustomerContent;
            TableRelation = if ("NGT Budget Reason Code" = const(Transfer)) NGT_BudgetTransferJnlLine."Document No."
            else if ("NGT Budget Reason Code" = const(Revision)) NGT_BudgetRevisionJnlLine."Document No.";
        }
        field(64023; "NGT Source Line No."; Integer)
        {
            Caption = 'Source Line No.';
            DataClassification = CustomerContent;
        }
    }
}
