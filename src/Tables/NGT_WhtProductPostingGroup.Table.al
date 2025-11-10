table 50141 "WHT Product Posting Group"
{
    Caption = 'WHT Product Posting Group';
    LookupPageID = "WHT Product Posting Group";
    fields
    {
        field(1; Code; Code[20])
        {
            Caption = 'Code';
        }
        field(2; Description; Text[50])
        {
            Caption = 'Description';
        }
    }
    keys
    {
        key(Key1; Code)
        {
        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; Code, Description)
        {
        }
    }
}