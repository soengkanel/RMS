/// <summary>
/// Stores budget validation log entries for audit and reporting.
/// </summary>
table 64207 NGT_BudgetValidationLog
{
    Caption = 'Budget Validation Log';
    DataClassification = CustomerContent;
    LookupPageId = NGT_BudgetValidationLog;
    DrillDownPageId = NGT_BudgetValidationLog;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
            AutoIncrement = true;
        }
        field(10; "Validation DateTime"; DateTime)
        {
            Caption = 'Validation DateTime';
            DataClassification = CustomerContent;
        }
        field(11; "Validation Date"; Date)
        {
            Caption = 'Validation Date';
            DataClassification = CustomerContent;
        }
        field(20; "Document Type"; Enum "Purchase Document Type")
        {
            Caption = 'Document Type';
            DataClassification = CustomerContent;
        }
        field(21; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(22; "Document Line No."; Integer)
        {
            Caption = 'Document Line No.';
            DataClassification = CustomerContent;
        }
        field(30; "G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No.";
        }
        field(31; "Global Dimension 1 Code"; Code[20])
        {
            Caption = 'Global Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,1';
        }
        field(32; "Global Dimension 2 Code"; Code[20])
        {
            Caption = 'Global Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,2';
        }
        field(40; "Requested Amount"; Decimal)
        {
            Caption = 'Requested Amount';
            DataClassification = CustomerContent;
        }
        field(41; "Allocated Amount"; Decimal)
        {
            Caption = 'Allocated Amount';
            DataClassification = CustomerContent;
        }
        field(42; "Available Amount"; Decimal)
        {
            Caption = 'Available Amount';
            DataClassification = CustomerContent;
        }
        field(43; "Pre-Encumbrance Amount"; Decimal)
        {
            Caption = 'Pre-Encumbrance Amount';
            DataClassification = CustomerContent;
        }
        field(44; "Encumbrance Amount"; Decimal)
        {
            Caption = 'Encumbrance Amount';
            DataClassification = CustomerContent;
        }
        field(45; "Consumed Amount"; Decimal)
        {
            Caption = 'Consumed Amount';
            DataClassification = CustomerContent;
        }
        field(50; "Validation Result"; Enum NGT_BudgetValidationResult)
        {
            Caption = 'Validation Result';
            DataClassification = CustomerContent;
        }
        field(51; "Validation Message"; Text[250])
        {
            Caption = 'Validation Message';
            DataClassification = CustomerContent;
        }
        field(60; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(70; "Source Type"; Option)
        {
            Caption = 'Source Type';
            DataClassification = CustomerContent;
            OptionCaption = ' ,Purchase Document,General Journal,Budget Transfer,Budget Revision';
            OptionMembers = " ","Purchase Document","General Journal","Budget Transfer","Budget Revision";
        }
        field(80; "Period Start"; Date)
        {
            Caption = 'Period Start';
            DataClassification = CustomerContent;
        }
        field(81; "Period End"; Date)
        {
            Caption = 'Period End';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(DateTime; "Validation DateTime")
        {
        }
        key(Document; "Document Type", "Document No.", "Document Line No.")
        {
        }
        key(Result; "Validation Result", "Validation Date")
        {
        }
        key(Account; "G/L Account No.", "Validation Date")
        {
        }
    }

    trigger OnInsert()
    begin
        "Validation DateTime" := CurrentDateTime();
        "Validation Date" := Today();
        "User ID" := CopyStr(UserId(), 1, MaxStrLen("User ID"));
    end;

    #region Public Methods

    /// <summary>
    /// Creates a log entry from a budget snapshot.
    /// </summary>
    /// <param name="BudgetSnapshot">The snapshot to log.</param>
    /// <param name="SourceType">The source type.</param>
    /// <param name="DocumentType">The document type.</param>
    /// <param name="DocumentNo">The document number.</param>
    /// <param name="LineNo">The line number.</param>
    procedure CreateFromSnapshot(BudgetSnapshot: Record NGT_BudgetSnapshot; SourceType: Option; DocumentType: Enum "Purchase Document Type"; DocumentNo: Code[20]; LineNo: Integer)
    begin
        Init();
        "Source Type" := SourceType;
        "Document Type" := DocumentType;
        "Document No." := DocumentNo;
        "Document Line No." := LineNo;
        "G/L Account No." := BudgetSnapshot."G/L Account No.";
        "Global Dimension 1 Code" := BudgetSnapshot."Global Dimension 1 Code";
        "Global Dimension 2 Code" := BudgetSnapshot."Global Dimension 2 Code";
        "Requested Amount" := BudgetSnapshot."Requested Amount";
        "Allocated Amount" := BudgetSnapshot."Allocated Amount";
        "Available Amount" := BudgetSnapshot."Available Amount";
        "Pre-Encumbrance Amount" := BudgetSnapshot."Pre-Encumbrance Amount";
        "Encumbrance Amount" := BudgetSnapshot."Encumbrance Amount";
        "Consumed Amount" := BudgetSnapshot."Consumed Amount";
        "Validation Result" := BudgetSnapshot."Validation Result";
        "Validation Message" := BudgetSnapshot."Validation Message";
        "Period Start" := BudgetSnapshot."Period Start";
        "Period End" := BudgetSnapshot."Period End";
        Insert(true);
    end;

    #endregion
}
