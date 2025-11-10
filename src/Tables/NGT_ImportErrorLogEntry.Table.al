table 50150 "NGT_ImportErrorLogEntry"
{
    Caption = 'NGT_ImportErrorLogEntry';
    DataClassification = CustomerContent;

    fields
    {
        field(1; ErrorNo; Integer)
        {
            Caption = 'Error No.';
            DataClassification = CustomerContent;
        }
        field(2; RowNo; Integer)
        {
            Caption = 'Row No.';
            DataClassification = CustomerContent;
        }
        field(3; Information; Text[250])
        {
            Caption = 'Information';
            DataClassification = CustomerContent;
        }
        field(4; "Date and Time imported"; DateTime)
        {
            Caption = 'Date and Time imported';
            DataClassification = ToBeClassified;
        }
        field(5; "User Id"; Code[50])
        {
            Caption = 'User Id';
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; ErrorNo)
        {
            Clustered = true;
        }
    }
}
