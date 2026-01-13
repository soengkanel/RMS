/// <summary>
/// Budget Journal Batch table for organizing budget journal entries.
/// Links to Budget Journal Template and inherits template settings.
/// </summary>
table 64211 NGT_BudgetJournalBatch
{
    Caption = 'Budget Journal Batch';
    DataClassification = CustomerContent;
    LookupPageId = NGT_BudgetJnlBatches;
    DrillDownPageId = NGT_BudgetJnlBatches;

    fields
    {
        field(1; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            DataClassification = CustomerContent;
            NotBlank = true;
            TableRelation = NGT_BudgetJournalTemplate.Name;
        }
        field(2; Name; Code[10])
        {
            Caption = 'Name';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(10; "Ignore Template Restriction"; Boolean)
        {
            Caption = 'Ignore Template Restriction';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Ignore Template Restriction" then
                    if not CanIgnoreTemplateRestriction() then
                        Error(CannotIgnoreRestrictionErr);
            end;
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
        field(30; "Override Max Line Amount"; Decimal)
        {
            Caption = 'Override Max Line Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
            BlankZero = true;
        }
        field(31; "Override Max Batch Amount"; Decimal)
        {
            Caption = 'Override Max Batch Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
            BlankZero = true;
        }
        field(40; "Override Require Approval"; Option)
        {
            Caption = 'Override Require Approval';
            DataClassification = CustomerContent;
            OptionCaption = 'Use Template,Yes,No';
            OptionMembers = "Use Template",Yes,No;
        }
        field(41; "Override Approver User ID"; Code[50])
        {
            Caption = 'Override Approver User ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }
        field(50; "Override Reason Code"; Code[10])
        {
            Caption = 'Override Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(60; "No. of Lines"; Integer)
        {
            Caption = 'No. of Lines';
            FieldClass = FlowField;
            CalcFormula = count(NGT_BudgetTransferJnlLine where("Journal Template Name" = field("Journal Template Name"), "Batch Name" = field(Name)));
            Editable = false;
        }
        field(70; Blocked; Boolean)
        {
            Caption = 'Blocked';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Journal Template Name", Name)
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; Name, Description) { }
    }

    trigger OnInsert()
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        JnlTemplate.Get("Journal Template Name");
        JnlTemplate.CheckBlocked();
    end;

    trigger OnModify()
    begin
        CheckBlocked();
    end;

    trigger OnDelete()
    begin
        CheckBlocked();
        DeleteJournalLines();
    end;

    var
        UserNotFoundErr: Label 'User ID %1 does not exist.', Comment = '%1=User ID';
        UserNotAllowedErr: Label 'User %1 is not allowed to use batch %2.', Comment = '%1=User ID, %2=Batch Name';
        BatchBlockedErr: Label 'Batch %1 is blocked.', Comment = '%1=Batch Name';
        CannotIgnoreRestrictionErr: Label 'You do not have permission to ignore template restrictions.';

    local procedure CheckBlocked()
    begin
        if Blocked then
            Error(BatchBlockedErr, Name);
    end;

    local procedure DeleteJournalLines()
    var
        TransferJnlLine: Record NGT_BudgetTransferJnlLine;
        RevisionJnlLine: Record NGT_BudgetRevisionJnlLine;
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        if JnlTemplate.Get("Journal Template Name") then begin
            case JnlTemplate.Type of
                JnlTemplate.Type::Transfer:
                    begin
                        TransferJnlLine.SetRange("Journal Template Name", "Journal Template Name");
                        TransferJnlLine.SetRange("Batch Name", Name);
                        TransferJnlLine.DeleteAll(true);
                    end;
                JnlTemplate.Type::Revision:
                    begin
                        RevisionJnlLine.SetRange("Journal Template Name", "Journal Template Name");
                        RevisionJnlLine.SetRange("Batch Name", Name);
                        RevisionJnlLine.DeleteAll(true);
                    end;
            end;
        end;
    end;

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

    local procedure CanIgnoreTemplateRestriction(): Boolean
    begin
        // Add permission check logic here if needed
        // For now, allow all users with access to the batch
        exit(true);
    end;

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
    /// </summary>
    procedure ValidateUserAccess()
    begin
        CheckBlocked();

        if not IsUserAllowed() then
            Error(UserNotAllowedErr, UserId(), Name);
    end;

    /// <summary>
    /// Gets the effective max line amount (batch override or template default).
    /// </summary>
    /// <returns>The effective max line amount.</returns>
    procedure GetEffectiveMaxLineAmount(): Decimal
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        if "Override Max Line Amount" <> 0 then
            exit("Override Max Line Amount");

        if JnlTemplate.Get("Journal Template Name") then
            exit(JnlTemplate."Max Line Amount");

        exit(0);
    end;

    /// <summary>
    /// Gets the effective max batch amount (batch override or template default).
    /// </summary>
    /// <returns>The effective max batch amount.</returns>
    procedure GetEffectiveMaxBatchAmount(): Decimal
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        if "Override Max Batch Amount" <> 0 then
            exit("Override Max Batch Amount");

        if JnlTemplate.Get("Journal Template Name") then
            exit(JnlTemplate."Max Batch Amount");

        exit(0);
    end;

    /// <summary>
    /// Gets whether approval is required (batch override or template default).
    /// </summary>
    /// <returns>True if approval is required.</returns>
    procedure GetEffectiveRequireApproval(): Boolean
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        case "Override Require Approval" of
            "Override Require Approval"::Yes:
                exit(true);
            "Override Require Approval"::No:
                exit(false);
            "Override Require Approval"::"Use Template":
                begin
                    if JnlTemplate.Get("Journal Template Name") then
                        exit(JnlTemplate."Require Approval");
                    exit(false);
                end;
        end;
    end;

    /// <summary>
    /// Gets the effective approver user ID.
    /// </summary>
    /// <returns>The effective approver user ID.</returns>
    procedure GetEffectiveApproverUserID(): Code[50]
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        if "Override Approver User ID" <> '' then
            exit("Override Approver User ID");

        if JnlTemplate.Get("Journal Template Name") then
            exit(JnlTemplate."Default Approver User ID");

        exit('');
    end;

    /// <summary>
    /// Gets the transfer restriction for this batch.
    /// </summary>
    /// <returns>The effective transfer restriction.</returns>
    procedure GetEffectiveTransferRestriction(): Enum NGT_TransferRestriction
    var
        JnlTemplate: Record NGT_BudgetJournalTemplate;
    begin
        if "Ignore Template Restriction" then
            exit(NGT_TransferRestriction::None);

        if JnlTemplate.Get("Journal Template Name") then
            exit(JnlTemplate."Transfer Restriction");

        exit(NGT_TransferRestriction::None);
    end;

    /// <summary>
    /// Gets the template record for this batch.
    /// </summary>
    /// <param name="JnlTemplate">The template record variable.</param>
    /// <returns>True if template found.</returns>
    procedure GetTemplate(var JnlTemplate: Record NGT_BudgetJournalTemplate): Boolean
    begin
        exit(JnlTemplate.Get("Journal Template Name"));
    end;
}
