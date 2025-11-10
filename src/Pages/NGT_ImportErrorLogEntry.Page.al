page 50159 "NGT_ImportErrorLogEntry"
{
    Caption = 'Import Error Logs';
    PageType = List;
    SourceTable = NGT_ImportErrorLogEntry;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(ErrorNo; Rec.ErrorNo)
                {
                    ApplicationArea = All;
                }
                field(LineNo; Rec.RowNo)
                {
                    ApplicationArea = All;
                }
                field(Information; Rec.Information)
                {
                    ApplicationArea = All;
                }
                field("User Id"; Rec."User Id")
                {
                    ApplicationArea = All;
                }
                field("Date and Time imported"; Rec."Date and Time imported")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
