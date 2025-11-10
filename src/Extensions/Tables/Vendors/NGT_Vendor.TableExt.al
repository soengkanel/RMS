tableextension 50144 "NGT_VendorCard" extends Vendor
{
    fields
    {
        //Add changes to table fields here
        field(50140; "WHT Business Posting Group"; Code[20])
        {
            Caption = 'WHT Business Posting Group';
            TableRelation = "WHT Business Posting Group";
        }
        field(50141; NameKH; Text[250])
        {
            Caption = 'Name (KH)';
            DataClassification = CustomerContent;
        }
        field(50142; AddressKH; Text[250])
        {
            Caption = 'Address (KH)';
            DataClassification = CustomerContent;
        }
    }
    var
        myInt: Integer;
}