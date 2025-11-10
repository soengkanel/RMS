tableextension 50101 "NGT_UserSetup" extends "User Setup"
{
    fields
    {
        field(50150; "Run PSI Report"; Boolean)
        {
            Caption = 'Run Posted Sales Invoice Report';
            DataClassification = ToBeClassified;
        }
        field(50100; "Salary Tax Report Access"; Boolean)
        {
            Caption = 'Salary Tax Report Access';
            DataClassification = ToBeClassified;
        }
        field(50101; "PLT Report Access"; Boolean)
        {
            Caption = 'PLT Report Access';
            DataClassification = ToBeClassified;
        }
        field(50102; "WHT Report Access"; Boolean)
        {
            Caption = 'WHT Report Access';
            DataClassification = ToBeClassified;
        }
    }
}