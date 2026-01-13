/// <summary>
/// Journal line for budget revisions (adjustments).
/// Revisions increase or decrease budget allocations.
/// </summary>
table 64206 NGT_BudgetRevisionJnlLine
{
    Caption = 'Budget Revision Journal Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            DataClassification = CustomerContent;
            NotBlank = true;
            TableRelation = NGT_BudgetJournalTemplate.Name where(Type = const(Revision));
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
        field(20; "G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No." where("Account Type" = const(Posting));

            trigger OnValidate()
            begin
                ValidateAccount();
            end;
        }
        field(21; "Global Dimension 1 Code"; Code[20])
        {
            Caption = 'Global Dimension 1 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(22; "Global Dimension 2 Code"; Code[20])
        {
            Caption = 'Global Dimension 2 Code';
            DataClassification = CustomerContent;
            CaptionClass = '1,1,2';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(30; "Revision Type"; Option)
        {
            Caption = 'Revision Type';
            DataClassification = CustomerContent;
            OptionCaption = 'Increase,Decrease';
            OptionMembers = Increase,Decrease;

            trigger OnValidate()
            begin
                UpdateAmount();
            end;
        }
        field(31; Amount; Decimal)
        {
            Caption = 'Amount';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                ValidateAmount();
                UpdateRevisionType();
            end;
        }
        field(32; "Absolute Amount"; Decimal)
        {
            Caption = 'Absolute Amount';
            DataClassification = CustomerContent;
            MinValue = 0;

            trigger OnValidate()
            begin
                ValidateAbsoluteAmount();
                UpdateAmount();
            end;
        }
        field(40; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(41; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(50; Status; Option)
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            OptionCaption = 'Open,Pending Approval,Approved,Rejected,Posted';
            OptionMembers = Open,"Pending Approval",Approved,Rejected,Posted;
            Editable = false;
        }
        field(51; "Approved By"; Code[50])
        {
            Caption = 'Approved By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(52; "Approved DateTime"; DateTime)
        {
            Caption = 'Approved DateTime';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(60; "Current Budget"; Decimal)
        {
            Caption = 'Current Budget';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(61; "New Budget"; Decimal)
        {
            Caption = 'New Budget';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(70; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(71; "Created DateTime"; DateTime)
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
        NegativeNotAllowedErr: Label 'Negative revisions are not allowed for this template.';
        AccountBlockedErr: Label 'G/L Account %1 is blocked.', Comment = '%1=Account No.';
        PostingDateErr: Label 'Posting Date must be within an open accounting period.';
        NegativeBudgetErr: Label 'This revision would result in negative budget. Current: %1, Revision: %2.', Comment = '%1=Current, %2=Revision';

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

    local procedure ValidateAccount()
    var
        GLAccount: Record "G/L Account";
    begin
        if "G/L Account No." = '' then
            exit;

        if GLAccount.Get("G/L Account No.") then
            if GLAccount.Blocked then
                Error(AccountBlockedErr, "G/L Account No.");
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

        // Check if negative allowed
        if Amount < 0 then
            if JnlTemplate.Get("Journal Template Name") then
                if not JnlTemplate."Allow Negative Revision" then
                    Error(NegativeNotAllowedErr);
    end;

    local procedure ValidateAbsoluteAmount()
    var
        MaxAmount: Decimal;
    begin
        if JnlBatch.Get("Journal Template Name", "Batch Name") then begin
            MaxAmount := JnlBatch.GetEffectiveMaxLineAmount();
            if (MaxAmount > 0) and ("Absolute Amount" > MaxAmount) then
                Error('Amount %1 exceeds the maximum line amount %2.', "Absolute Amount", MaxAmount);
        end;
    end;

    local procedure UpdateAmount()
    begin
        if "Revision Type" = "Revision Type"::Increase then
            Amount := Abs("Absolute Amount")
        else
            Amount := -Abs("Absolute Amount");

        CalculateNewBudget();
    end;

    local procedure UpdateRevisionType()
    begin
        if Amount >= 0 then
            "Revision Type" := "Revision Type"::Increase
        else
            "Revision Type" := "Revision Type"::Decrease;

        "Absolute Amount" := Abs(Amount);
        CalculateNewBudget();
    end;

    local procedure CalculateNewBudget()
    begin
        "New Budget" := "Current Budget" + Amount;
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
        TestField("G/L Account No.");

        if Amount = 0 then
            FieldError(Amount);

        // Check reason code requirement from template
        if JnlTemplate.Get("Journal Template Name") then begin
            ReasonCodeRequired := JnlTemplate."Reason Code Mandatory";

            if Amount < 0 then
                if not JnlTemplate."Allow Negative Revision" then
                    Error(NegativeNotAllowedErr);
        end;

        if ReasonCodeRequired and ("Reason Code" = '') then
            Error(ReasonCodeMandatoryErr);

        // Check if negative revision would make budget negative
        if Amount < 0 then
            if ("Current Budget" + Amount) < 0 then
                Error(NegativeBudgetErr, "Current Budget", Amount);
    end;

    /// <summary>
    /// Refreshes the current budget amount from G/L Budget Entries.
    /// </summary>
    procedure RefreshCurrentBudget()
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        BudgetSnapshotHelper: Codeunit NGT_BudgetSnapshotHelper;
        PeriodStart: Date;
        PeriodEnd: Date;
    begin
        if "G/L Account No." = '' then begin
            "Current Budget" := 0;
            "New Budget" := Amount;
            exit;
        end;

        BudgetControlSetup.GetSetup();

        if "Posting Date" = 0D then
            "Posting Date" := WorkDate();

        // Get current allocated budget
        "Current Budget" := BudgetSnapshotHelper.CalculateAllocatedBudget(
            BudgetControlSetup."G/L Budget Name",
            "G/L Account No.",
            CalcDate('<-CY>', "Posting Date"),
            CalcDate('<CY>', "Posting Date"),
            "Global Dimension 1 Code",
            "Global Dimension 2 Code");

        CalculateNewBudget();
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
        if not (Status in [Status::Rejected, Status::"Pending Approval"]) then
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
        RevisionJnlLine: Record NGT_BudgetRevisionJnlLine;
    begin
        RevisionJnlLine.SetRange("Journal Template Name", TemplateName);
        RevisionJnlLine.SetRange("Batch Name", BatchName);
        if RevisionJnlLine.FindLast() then
            exit(RevisionJnlLine."Line No." + 10000);
        exit(10000);
    end;

    #endregion
}
