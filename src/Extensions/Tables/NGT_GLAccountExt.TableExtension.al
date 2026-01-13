/// <summary>
/// Extends G/L Account with budget control fields.
/// Allows excluding specific accounts (like Salaries) from budget validation.
/// </summary>
tableextension 64402 NGT_GLAccountExt extends "G/L Account"
{
    fields
    {
        field(64030; "NGT Disable Budget Check"; Boolean)
        {
            Caption = 'Disable Budget Check';
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                ConfirmQst: Label 'Disabling budget check for this account will exclude it from all budget validations. Are you sure?';
            begin
                if "NGT Disable Budget Check" then
                    if not Confirm(ConfirmQst) then
                        Error('');
            end;
        }
        field(64031; "NGT Budget Check Disabled By"; Code[50])
        {
            Caption = 'Budget Check Disabled By';
            DataClassification = CustomerContent;
            Editable = false;
            TableRelation = User."User Name";
        }
        field(64032; "NGT Budget Check Disabled Date"; DateTime)
        {
            Caption = 'Budget Check Disabled Date';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    trigger OnBeforeModify()
    begin
        if "NGT Disable Budget Check" <> xRec."NGT Disable Budget Check" then begin
            if "NGT Disable Budget Check" then begin
                "NGT Budget Check Disabled By" := CopyStr(UserId, 1, MaxStrLen("NGT Budget Check Disabled By"));
                "NGT Budget Check Disabled Date" := CurrentDateTime;
            end else begin
                Clear("NGT Budget Check Disabled By");
                Clear("NGT Budget Check Disabled Date");
            end;
        end;
    end;
}
