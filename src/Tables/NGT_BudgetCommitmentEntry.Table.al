/// <summary>
/// Stores budget commitment entries for tracking pre-encumbrance, encumbrance,
/// adjustments, and consumption against budget allocations.
/// </summary>
table 64203 NGT_BudgetCommitmentEntry
{
    Caption = 'Budget Commitment Entry';
    DataClassification = CustomerContent;
    LookupPageId = NGT_BudgetCommitmentEntries;
    DrillDownPageId = NGT_BudgetCommitmentEntries;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
            AutoIncrement = true;
        }
        field(10; "Entry Type"; Enum NGT_BudgetEntryType)
        {
            Caption = 'Entry Type';
            DataClassification = CustomerContent;
        }
        field(11; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            DataClassification = CustomerContent;
        }
        field(12; "Document Type"; Enum "Purchase Document Type")
        {
            Caption = 'Document Type';
            DataClassification = CustomerContent;
        }
        field(13; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(14; "Document Line No."; Integer)
        {
            Caption = 'Document Line No.';
            DataClassification = CustomerContent;
        }
        field(20; "G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No.";
        }
        field(21; Amount; Decimal)
        {
            Caption = 'Amount';
            DataClassification = CustomerContent;
        }
        field(30; "Global Dimension 1 Code"; Code[20])
        {
            Caption = 'Global Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(31; "Global Dimension 2 Code"; Code[20])
        {
            Caption = 'Global Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,2';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(32; "Dimension Set ID"; Integer)
        {
            Caption = 'Dimension Set ID';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Set Entry"."Dimension Set ID";
        }
        field(40; "Source Type"; Option)
        {
            Caption = 'Source Type';
            DataClassification = CustomerContent;
            OptionCaption = ' ,Purchase Requisition,Purchase Order,Purchase Invoice,General Journal';
            OptionMembers = " ","Purchase Requisition","Purchase Order","Purchase Invoice","General Journal";
        }
        field(41; "Source No."; Code[20])
        {
            Caption = 'Source No.';
            DataClassification = CustomerContent;
        }
        field(42; "Source Line No."; Integer)
        {
            Caption = 'Source Line No.';
            DataClassification = CustomerContent;
        }
        field(50; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }
        field(51; "Created DateTime"; DateTime)
        {
            Caption = 'Created DateTime';
            DataClassification = CustomerContent;
        }
        field(60; Reversed; Boolean)
        {
            Caption = 'Reversed';
            DataClassification = CustomerContent;
        }
        field(61; "Reversed by Entry No."; Integer)
        {
            Caption = 'Reversed by Entry No.';
            DataClassification = CustomerContent;
            TableRelation = NGT_BudgetCommitmentEntry."Entry No.";
        }
        field(62; "Reversal Entry No."; Integer)
        {
            Caption = 'Reversal Entry No.';
            DataClassification = CustomerContent;
            TableRelation = NGT_BudgetCommitmentEntry."Entry No.";
        }
        field(70; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(GLAccount; "G/L Account No.", "Posting Date", "Entry Type")
        {
            SumIndexFields = Amount;
        }
        key(Document; "Document Type", "Document No.", "Document Line No.")
        {
        }
        key(Source; "Source Type", "Source No.", "Source Line No.")
        {
        }
        key(Dimensions; "G/L Account No.", "Posting Date", "Global Dimension 1 Code", "Global Dimension 2 Code", "Entry Type")
        {
            SumIndexFields = Amount;
        }
    }

    trigger OnInsert()
    begin
        if "Entry No." = 0 then
            "Entry No." := GetNextEntryNo();

        "User ID" := CopyStr(UserId(), 1, MaxStrLen("User ID"));
        "Created DateTime" := CurrentDateTime();
    end;

    var
        CannotModifyErr: Label 'You cannot modify a budget commitment entry.';
        CannotDeleteErr: Label 'You cannot delete a budget commitment entry. Use reversal instead.';

    trigger OnModify()
    begin
        Error(CannotModifyErr);
    end;

    trigger OnDelete()
    begin
        if not Reversed then
            Error(CannotDeleteErr);
    end;

    #region Public Methods

    /// <summary>
    /// Creates a new commitment entry with the specified parameters.
    /// </summary>
    /// <param name="EntryType">The type of budget entry.</param>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <param name="PostingDate">The posting date.</param>
    /// <param name="EntryAmount">The amount.</param>
    /// <param name="DimensionSetID">The dimension set ID.</param>
    /// <param name="SourceType">The source document type.</param>
    /// <param name="SourceNo">The source document number.</param>
    /// <param name="SourceLineNo">The source line number.</param>
    /// <param name="EntryDescription">The description.</param>
    /// <returns>The entry number of the created entry.</returns>
    procedure CreateEntry(EntryType: Enum NGT_BudgetEntryType; GLAccountNo: Code[20]; PostingDate: Date; EntryAmount: Decimal; DimensionSetID: Integer; SourceType: Option; SourceNo: Code[20]; SourceLineNo: Integer; EntryDescription: Text[100]): Integer
    var
        DimensionSetEntry: Record "Dimension Set Entry";
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        Init();
        "Entry Type" := EntryType;
        "G/L Account No." := GLAccountNo;
        "Posting Date" := PostingDate;
        Amount := EntryAmount;
        "Dimension Set ID" := DimensionSetID;
        "Source Type" := SourceType;
        "Source No." := SourceNo;
        "Source Line No." := SourceLineNo;
        Description := EntryDescription;

        // Set global dimensions from dimension set
        GeneralLedgerSetup.Get();
        if DimensionSetEntry.Get(DimensionSetID, GeneralLedgerSetup."Global Dimension 1 Code") then
            "Global Dimension 1 Code" := DimensionSetEntry."Dimension Value Code";
        if DimensionSetEntry.Get(DimensionSetID, GeneralLedgerSetup."Global Dimension 2 Code") then
            "Global Dimension 2 Code" := DimensionSetEntry."Dimension Value Code";

        Insert(true);
        exit("Entry No.");
    end;

    /// <summary>
    /// Reverses this commitment entry by creating a reversing entry.
    /// </summary>
    /// <returns>The entry number of the reversing entry.</returns>
    procedure ReverseEntry(): Integer
    var
        ReversalEntry: Record NGT_BudgetCommitmentEntry;
    begin
        if Reversed then
            exit(0);

        ReversalEntry.Init();
        ReversalEntry."Entry Type" := "Entry Type";
        ReversalEntry."G/L Account No." := "G/L Account No.";
        ReversalEntry."Posting Date" := WorkDate();
        ReversalEntry.Amount := -Amount;
        ReversalEntry."Dimension Set ID" := "Dimension Set ID";
        ReversalEntry."Global Dimension 1 Code" := "Global Dimension 1 Code";
        ReversalEntry."Global Dimension 2 Code" := "Global Dimension 2 Code";
        ReversalEntry."Source Type" := "Source Type";
        ReversalEntry."Source No." := "Source No.";
        ReversalEntry."Source Line No." := "Source Line No.";
        ReversalEntry.Description := CopyStr('Reversal: ' + Description, 1, MaxStrLen(ReversalEntry.Description));
        ReversalEntry."Reversal Entry No." := "Entry No.";
        ReversalEntry.Insert(true);

        // Mark original as reversed
        Reversed := true;
        "Reversed by Entry No." := ReversalEntry."Entry No.";
        Modify();

        exit(ReversalEntry."Entry No.");
    end;

    #endregion

    #region Private Helpers

    local procedure GetNextEntryNo(): Integer
    var
        BudgetCommitmentEntry: Record NGT_BudgetCommitmentEntry;
    begin
        BudgetCommitmentEntry.LockTable();
        if BudgetCommitmentEntry.FindLast() then
            exit(BudgetCommitmentEntry."Entry No." + 1);
        exit(1);
    end;

    #endregion
}
