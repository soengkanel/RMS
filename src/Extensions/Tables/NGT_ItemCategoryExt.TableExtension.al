/// <summary>
/// Extends Item Category with Expense Category toggle.
/// When enabled, budget validation uses Inventory Adjustment account
/// instead of the standard purchase account.
/// </summary>
tableextension 64403 NGT_ItemCategoryExt extends "Item Category"
{
    fields
    {
        field(64040; "NGT Expense Category"; Boolean)
        {
            Caption = 'Expense Category';
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                ConfirmQst: Label 'Setting this as an Expense Category will redirect budget validation from the Purchase account to the Inventory Adjustment account. Continue?';
            begin
                if "NGT Expense Category" then
                    if not Confirm(ConfirmQst) then
                        Error('');
            end;
        }
        field(64041; "NGT Budget G/L Account"; Code[20])
        {
            Caption = 'Budget G/L Account Override';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account" where("Account Type" = const(Posting));

            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
            begin
                if "NGT Budget G/L Account" <> '' then begin
                    GLAccount.Get("NGT Budget G/L Account");
                    GLAccount.TestField("Account Type", GLAccount."Account Type"::Posting);
                    GLAccount.TestField(Blocked, false);
                end;
            end;
        }
    }
}
