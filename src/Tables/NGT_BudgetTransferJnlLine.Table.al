/// <summary>
/// Journal line for budget transfers between accounts and dimensions.
/// Transfers move budget from source to destination without changing total allocation.
/// </summary>
table 64205 NGT_BudgetTransferJnlLine
{
    Caption = 'Budget Transfer Journal Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            DataClassification = CustomerContent;
            NotBlank = true;
            TableRelation = NGT_BudgetJournalTemplate.Name where(Type = const(Transfer));
        }
        field(2; "Batch Name"; Code[10])
        {
            Caption = 'Batch Name';
            DataClassification = CustomerContent;
            NotBlank = true;
            TableRelation = NGT_BudgetJournalBatch.Name where("Journal Template Name" = field("Journal Template Name"));

            trigger OnValidate()
            begin
                ValidateBatchAccess();
                ApplyBatchDefaults();
            end;
        }
        field(3; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = CustomerContent;
        }
        field(10; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                ValidatePostingDate();
            end;
        }
        field(11; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(20; "From G/L Account No."; Code[20])
        {
            Caption = 'From G/L Account No.';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No." where("Account Type" = const(Posting));

            trigger OnValidate()
            begin
                ValidateFromAccount();
            end;
        }
        field(21; "From Global Dim 1 Code"; Code[20])
        {
            Caption = 'From Global Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(22; "From Global Dim 2 Code"; Code[20])
        {
            Caption = 'From Global Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,2';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(30; "To G/L Account No."; Code[20])
        {
            Caption = 'To G/L Account No.';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No." where("Account Type" = const(Posting));

            trigger OnValidate()
            begin
                ValidateToAccount();
            end;
        }
        field(31; "To Global Dim 1 Code"; Code[20])
        {
            Caption = 'To Global Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(32; "To Global Dim 2 Code"; Code[20])
        {
            Caption = 'To Global Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,2';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(40; Amount; Decimal)
        {
            Caption = 'Amount';
            DataClassification = CustomerContent;
            MinValue = 0;

            trigger OnValidate()
            begin
                ValidateAmount();
            end;
        }
        field(50; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(51; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(60; Status; Option)
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            OptionCaption = 'Open,Pending Approval,Approved,Rejected,Posted';
            OptionMembers = Open,"Pending Approval",Approved,Rejected,Posted;
            Editable = false;
        }
        field(61; "Approved By"; Code[50])
        {
            Caption = 'Approved By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(62; "Approved DateTime"; DateTime)
        {
            Caption = 'Approved DateTime';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(70; "Source Available"; Decimal)
        {
            Caption = 'Source Available';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(80; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(81; "Created DateTime"; DateTime)
        {
            Caption = 'Created DateTime';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Journal Template Name", "Batch Name", "Line No.")
        {
            Clustered = true;
        }
        key(Status; Status)
        {
        }
        key(PostingDate; "Posting Date")
        {
        }
    }

    trigger OnInsert()
    begin
        "Created By" := CopyStr(UserId(), 1, MaxStrLen("Created By"));
        "Created DateTime" := CurrentDateTime();
        ValidateBatchAccess();
    end;

    trigger OnModify()
    begin
        TestStatusOpen();
    end;

    trigger OnDelete()
    begin
        TestStatusOpen();
    end;

    var
        JnlBatch: Record NGT_BudgetJournalBatch;
        JnlTemplate: Record NGT_BudgetJournalTemplate;
        StatusNotOpenErr: Label 'You cannot modify a line with status %1.', Comment = '%1=Status';
        ReasonCodeMandatoryErr: Label 'Reason Code is mandatory for this batch.';
        SameAccountErr: Label 'From and To accounts with same dimensions would result in no transfer.';
        AccountBlockedErr: Label 'G/L Account %1 is blocked.', Comment = '%1=Account No.';
        PostingDateErr: Label 'Posting Date must be within an open accounting period.';
        TransferRestrictionErr: Label 'Transfer restriction violation: %1', Comment = '%1=Restriction message';

    #region Validation

    local procedure ValidateBatchAccess()
    begin
        if not JnlBatch.Get("Journal Template Name", "Batch Name") then
            exit;

        JnlBatch.ValidateUserAccess();
    end;

    local procedure ApplyBatchDefaults()
    begin
        if not JnlBatch.Get("Journal Template Name", "Batch Name") then
            exit;

        if "Reason Code" = '' then
            if JnlBatch."Override Reason Code" <> '' then
                "Reason Code" := JnlBatch."Override Reason Code"
            else
                if JnlTemplate.Get("Journal Template Name") then
                    "Reason Code" := JnlTemplate."Default Reason Code";
    end;

    local procedure ValidatePostingDate()
    var
        AccountingPeriod: Record "Accounting Period";
    begin
        if "Posting Date" = 0D then
            exit;

        AccountingPeriod.SetRange(Closed, false);
        AccountingPeriod.SetFilter("Starting Date", '<=%1', "Posting Date");
        if AccountingPeriod.IsEmpty() then
            Error(PostingDateErr);
    end;

    local procedure ValidateFromAccount()
    var
        GLAccount: Record "G/L Account";
    begin
        if "From G/L Account No." = '' then
            exit;

        if GLAccount.Get("From G/L Account No.") then
            if GLAccount.Blocked then
                Error(AccountBlockedErr, "From G/L Account No.");

        CheckSameAccountDimensions();
    end;

    local procedure ValidateToAccount()
    var
        GLAccount: Record "G/L Account";
    begin
        if "To G/L Account No." = '' then
            exit;

        if GLAccount.Get("To G/L Account No.") then
            if GLAccount.Blocked then
                Error(AccountBlockedErr, "To G/L Account No.");

        CheckSameAccountDimensions();
    end;

    local procedure ValidateAmount()
    var
        MaxAmount: Decimal;
    begin
        if JnlBatch.Get("Journal Template Name", "Batch Name") then begin
            MaxAmount := JnlBatch.GetEffectiveMaxLineAmount();
            if (MaxAmount > 0) and (Abs(Amount) > MaxAmount) then
                Error('Amount %1 exceeds the maximum line amount %2.', Abs(Amount), MaxAmount);
        end;
    end;

    local procedure CheckSameAccountDimensions()
    begin
        if ("From G/L Account No." <> '') and ("To G/L Account No." <> '') then
            if ("From G/L Account No." = "To G/L Account No.") and
               ("From Global Dim 1 Code" = "To Global Dim 1 Code") and
               ("From Global Dim 2 Code" = "To Global Dim 2 Code") then
                Error(SameAccountErr);
    end;

    local procedure ValidateTransferRestriction()
    var
        Restriction: Enum NGT_TransferRestriction;
    begin
        if not JnlBatch.Get("Journal Template Name", "Batch Name") then
            exit;

        Restriction := JnlBatch.GetEffectiveTransferRestriction();

        case Restriction of
            Restriction::"Different G/L Accounts Only":
                if "From G/L Account No." = "To G/L Account No." then
                    Error(TransferRestrictionErr, 'This template only allows transfers between different G/L accounts.');
            Restriction::"Same G/L Different Dimensions":
                begin
                    if "From G/L Account No." <> "To G/L Account No." then
                        Error(TransferRestrictionErr, 'This template only allows transfers within the same G/L account.');
                    if ("From Global Dim 1 Code" = "To Global Dim 1 Code") and
                       ("From Global Dim 2 Code" = "To Global Dim 2 Code") then
                        Error(TransferRestrictionErr, 'This template requires different dimension codes for the transfer.');
                end;
        end;
    end;

    local procedure TestStatusOpen()
    begin
        if Status <> Status::Open then
            Error(StatusNotOpenErr, Status);
    end;

    #endregion

    #region Public Methods

    /// <summary>
    /// Validates the line before posting.
    /// </summary>
    procedure ValidateForPosting()
    var
        ReasonCodeRequired: Boolean;
    begin
        TestField("Posting Date");
        TestField("Document No.");
        TestField("From G/L Account No.");
        TestField("To G/L Account No.");
        TestField(Amount);

        // Check reason code requirement from template
        if JnlTemplate.Get("Journal Template Name") then
            ReasonCodeRequired := JnlTemplate."Reason Code Mandatory";

        if ReasonCodeRequired and ("Reason Code" = '') then
            Error(ReasonCodeMandatoryErr);

        CheckSameAccountDimensions();
        ValidateTransferRestriction();
    end;

    /// <summary>
    /// Sends the line for approval.
    /// </summary>
    procedure SendForApproval()
    begin
        TestStatusOpen();
        ValidateForPosting();
        Status := Status::"Pending Approval";
        Modify(true);
    end;

    /// <summary>
    /// Approves the line.
    /// </summary>
    procedure Approve()
    begin
        TestField(Status, Status::"Pending Approval");
        Status := Status::Approved;
        "Approved By" := CopyStr(UserId(), 1, MaxStrLen("Approved By"));
        "Approved DateTime" := CurrentDateTime();
        Modify(true);
    end;

    /// <summary>
    /// Rejects the line.
    /// </summary>
    procedure Reject()
    begin
        TestField(Status, Status::"Pending Approval");
        Status := Status::Rejected;
        Modify(true);
    end;

    /// <summary>
    /// Reopens a rejected line.
    /// </summary>
    procedure Reopen()
    begin
        if (Status <> Status::Rejected) and (Status <> Status::"Pending Approval") then
            TestField(Status, Status::Rejected);

        Status := Status::Open;
        "Approved By" := '';
        "Approved DateTime" := 0DT;
        Modify(true);
    end;

    /// <summary>
    /// Gets the next line number for the batch.
    /// </summary>
    /// <param name="TemplateName">The template name.</param>
    /// <param name="BatchName">The batch name.</param>
    /// <returns>The next available line number.</returns>
    procedure GetNextLineNo(TemplateName: Code[10]; BatchName: Code[10]): Integer
    var
        TransferJnlLine: Record NGT_BudgetTransferJnlLine;
    begin
        TransferJnlLine.SetRange("Journal Template Name", TemplateName);
        TransferJnlLine.SetRange("Batch Name", BatchName);
        if TransferJnlLine.FindLast() then
            exit(TransferJnlLine."Line No." + 10000);
        exit(10000);
    end;

    #endregion
}
