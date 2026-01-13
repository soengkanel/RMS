/// <summary>
/// Defines batch rules and restrictions for budget journals.
/// Controls user access, amount limits, and approval requirements.
/// </summary>
table 64204 NGT_BudgetJournalBatchRule
{
    Caption = 'Budget Journal Batch Rule';
    DataClassification = CustomerContent;
    LookupPageId = NGT_BudgetJnlBatchRules;
    DrillDownPageId = NGT_BudgetJnlBatchRules;

    fields
    {
        field(1; "Journal Type"; Option)
        {
            Caption = 'Journal Type';
            DataClassification = CustomerContent;
            OptionCaption = 'Transfer,Revision';
            OptionMembers = Transfer,Revision;
        }
        field(2; "Batch Name"; Code[10])
        {
            Caption = 'Batch Name';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        field(10; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(20; "Allowed User IDs"; Text[250])
        {
            Caption = 'Allowed User IDs';
            DataClassification = EndUserIdentifiableInformation;

            trigger OnValidate()
            begin
                if "Allowed User IDs" <> '' then
                    ValidateUserIDList("Allowed User IDs");
            end;
        }
        field(21; "Restrict to Allowed Users"; Boolean)
        {
            Caption = 'Restrict to Allowed Users';
            DataClassification = CustomerContent;
        }
        field(30; "Max Line Amount"; Decimal)
        {
            Caption = 'Max Line Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(31; "Max Batch Amount"; Decimal)
        {
            Caption = 'Max Batch Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(40; "Require Approval"; Boolean)
        {
            Caption = 'Require Approval';
            DataClassification = CustomerContent;
        }
        field(41; "Approver User ID"; Code[50])
        {
            Caption = 'Approver User ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }
        field(50; "Default Reason Code"; Code[10])
        {
            Caption = 'Default Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(51; "Reason Code Mandatory"; Boolean)
        {
            Caption = 'Reason Code Mandatory';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(60; "Allow Negative Revision"; Boolean)
        {
            Caption = 'Allow Negative Revision';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(61; "Allow Cross-Dimension Transfer"; Boolean)
        {
            Caption = 'Allow Cross-Dimension Transfer';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(62; "Restrict Transfer Type"; Option)
        {
            Caption = 'Restrict Transfer Type';
            DataClassification = CustomerContent;
            OptionCaption = 'None,Different G/L Accounts Only,Same G/L Different Dimensions';
            OptionMembers = "None","Different G/L Accounts Only","Same G/L Different Dimensions";

            trigger OnValidate()
            begin
                if "Restrict Transfer Type" = "Restrict Transfer Type"::"Same G/L Different Dimensions" then
                    "Allow Cross-Dimension Transfer" := true;
            end;
        }
        field(63; "Ignore Template Restriction"; Boolean)
        {
            Caption = 'Ignore Template Restriction';
            DataClassification = CustomerContent;
        }
        field(70; Blocked; Boolean)
        {
            Caption = 'Blocked';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Journal Type", "Batch Name")
        {
            Clustered = true;
        }
    }

    var
        UserNotFoundErr: Label 'User ID %1 does not exist.', Comment = '%1=User ID';
        UserNotAllowedErr: Label 'User %1 is not allowed to use batch %2.', Comment = '%1=User ID, %2=Batch Name';
        BatchBlockedErr: Label 'Batch %1 is blocked.', Comment = '%1=Batch Name';
        AmountExceedsLimitErr: Label 'Amount %1 exceeds the maximum line amount %2 for batch %3.', Comment = '%1=Amount, %2=Limit, %3=Batch';
        BatchAmountExceedsLimitErr: Label 'Batch total %1 exceeds the maximum batch amount %2.', Comment = '%1=Total, %2=Limit';

    #region Public Methods

    /// <summary>
    /// Checks if the current user is allowed to use this batch.
    /// </summary>
    /// <returns>True if user is allowed; otherwise, false.</returns>
    procedure IsUserAllowed(): Boolean
    begin
        exit(IsUserAllowed(UserId()));
    end;

    /// <summary>
    /// Checks if a specific user is allowed to use this batch.
    /// </summary>
    /// <param name="UserID">The user ID to check.</param>
    /// <returns>True if user is allowed; otherwise, false.</returns>
    procedure IsUserAllowed(UserID: Code[50]): Boolean
    begin
        if not "Restrict to Allowed Users" then
            exit(true);

        if "Allowed User IDs" = '' then
            exit(true);

        exit(StrPos(UpperCase("Allowed User IDs"), UpperCase(UserID)) > 0);
    end;

    /// <summary>
    /// Validates that the current user can use this batch.
    /// Throws an error if not allowed or batch is blocked.
    /// </summary>
    procedure ValidateUserAccess()
    begin
        if Blocked then
            Error(BatchBlockedErr, "Batch Name");

        if not IsUserAllowed() then
            Error(UserNotAllowedErr, UserId(), "Batch Name");
    end;

    /// <summary>
    /// Validates that an amount is within the batch line limit.
    /// </summary>
    /// <param name="Amount">The amount to validate.</param>
    procedure ValidateLineAmount(Amount: Decimal)
    begin
        if "Max Line Amount" = 0 then
            exit;

        if Abs(Amount) > "Max Line Amount" then
            Error(AmountExceedsLimitErr, Abs(Amount), "Max Line Amount", "Batch Name");
    end;

    /// <summary>
    /// Validates that the total batch amount is within limits.
    /// </summary>
    /// <param name="TotalAmount">The total batch amount.</param>
    procedure ValidateBatchAmount(TotalAmount: Decimal)
    begin
        if "Max Batch Amount" = 0 then
            exit;

        if Abs(TotalAmount) > "Max Batch Amount" then
            Error(BatchAmountExceedsLimitErr, Abs(TotalAmount), "Max Batch Amount");
    end;

    /// <summary>
    /// Gets the default batch rule, creating it if necessary.
    /// </summary>
    /// <param name="JournalType">The journal type.</param>
    /// <param name="BatchName">The batch name.</param>
    procedure GetOrCreateBatchRule(JournalType: Option; BatchName: Code[10])
    begin
        if not Get(JournalType, BatchName) then begin
            Init();
            "Journal Type" := JournalType;
            "Batch Name" := BatchName;
            "Reason Code Mandatory" := true;
            Insert(true);
        end;
    end;

    #endregion

    #region Private Helpers

    local procedure ValidateUserIDList(UserIDList: Text[250])
    var
        User: Record User;
        UserID: Text;
        Position: Integer;
        RemainingList: Text;
    begin
        RemainingList := UserIDList;

        while RemainingList <> '' do begin
            Position := StrPos(RemainingList, ',');
            if Position > 0 then begin
                UserID := CopyStr(RemainingList, 1, Position - 1);
                RemainingList := CopyStr(RemainingList, Position + 1);
            end else begin
                UserID := RemainingList;
                RemainingList := '';
            end;

            UserID := DelChr(UserID, '<>', ' ');
            if UserID <> '' then begin
                User.SetRange("User Name", UserID);
                if User.IsEmpty() then
                    Error(UserNotFoundErr, UserID);
            end;
        end;
    end;

    #endregion
}
