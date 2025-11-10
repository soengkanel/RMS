table 50149 UpdateGLEntries
{
  Caption = 'UpdateGLEntries';

  fields
  {
    field(1; "Entry No."; Integer)
    {
      Caption = 'Entry No.';
    }
    field(2; WHT_BusinessPostingGroup; Code[50])
    {
      Caption = 'WHT_BusinessPostingGroup';
    }
    field(3; WHT_ProductPostingGroup; Code[50])
    {
      Caption = 'WHT_ProductPostingGroup';
    }
    field(4; PLT_ProductPostingGroup; Code[50])
    {
      Caption = 'PLT_ProductPostingGroup';
    }
  }
  keys
  {
    key(PK; "Entry No.")
    {
    }
  }
}