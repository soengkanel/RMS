/// <summary>
/// Budget Journal Template table for controlling budget transfer and revision journals.
/// Defines template-level restrictions and workflow integration.
/// </summary>
table 64210 NGT_BudgetJournalTemplate
{
    Caption = 'Budget Journal Template';
    DataClassification = CustomerContent;
    LookupPageId = NGT_BudgetJnlTemplates;
    DrillDownPageId = NGT_BudgetJnlTemplates;

    fields
    {
        field(1; Name; Code[10])
        {
            Caption = 'Name';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        field(2; Description; Text[80])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(3; Type; Enum NGT_BudgetJournalType)
        {
            Caption = 'Type';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if Type <> xRec.Type then begin
                    CheckBatchesExist();
                    ClearTypeSpecificFields();
                end;
            end;
        }
        field(10; "Transfer Restriction"; Enum NGT_TransferRestriction)
        {
            Caption = 'Transfer Restriction';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if Type <> Type::Transfer then
                    Error(TransferOnlyFieldErr, FieldCaption("Transfer Restriction"));
            end;
        }
        field(11; "Allow Negative Revision"; Boolean)
        {
            Caption = 'Allow Negative Revision';
            DataClassification = CustomerContent;
            InitValue = true;

            trigger OnValidate()
            begin
                if Type <> Type::Revision then
                    Error(RevisionOnlyFieldErr, FieldCaption("Allow Negative Revision"));
            end;
        }
        field(20; "Reason Code Mandatory"; Boolean)
        {
            Caption = 'Reason Code Mandatory';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(21; "Default Reason Code"; Code[10])
        {
            Caption = 'Default Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(30; "Approval Workflow Code"; Code[20])
        {
            Caption = 'Approval Workflow Code';
            DataClassification = CustomerContent;
            TableRelation = "Workflow";
        }
        field(31; "Require Approval"; Boolean)
        {
            Caption = 'Require Approval';
            DataClassification = CustomerContent;
        }
        field(32; "Default Approver User ID"; Code[50])
        {
            Caption = 'Default Approver User ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }
        field(40; "Max Line Amount"; Decimal)
        {
            Caption = 'Max Line Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(41; "Max Batch Amount"; Decimal)
        {
            Caption = 'Max Batch Amount';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(50; "No. of Batches"; Integer)
        {
            Caption = 'No. of Batches';
            FieldClass = FlowField;
            CalcFormula = count(NGT_BudgetJournalBatch where("Journal Template Name" = field(Name)));
            Editable = false;
        }
        field(60; Blocked; Boolean)
        {
            Caption = 'Blocked';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; Name)
        {
            Clustered = true;
        }
        key(Type; Type) { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; Name, Description, Type) { }
    }

    trigger OnDelete()
    var
        BudgetJnlBatch: Record NGT_BudgetJournalBatch;
    begin
        BudgetJnlBatch.SetRange("Journal Template Name", Name);
        if not BudgetJnlBatch.IsEmpty() then
            Error(CannotDeleteWithBatchesErr, Name);
    end;

    var
        TransferOnlyFieldErr: Label '%1 can only be set for Transfer templates.', Comment = '%1=Field Caption';
        RevisionOnlyFieldErr: Label '%1 can only be set for Revision templates.', Comment = '%1=Field Caption';
        CannotDeleteWithBatchesErr: Label 'Cannot delete template %1 because it has associated batches.', Comment = '%1=Template Name';
        BatchesExistErr: Label 'Cannot change Type because batches exist for this template.';

    local procedure CheckBatchesExist()
    var
        BudgetJnlBatch: Record NGT_BudgetJournalBatch;
    begin
        BudgetJnlBatch.SetRange("Journal Template Name", Name);
        if not BudgetJnlBatch.IsEmpty() then
            Error(BatchesExistErr);
    end;

    local procedure ClearTypeSpecificFields()
    begin
        if Type = Type::Transfer then begin
            "Allow Negative Revision" := false;
        end else begin
            "Transfer Restriction" := "Transfer Restriction"::None;
        end;
    end;

    /// <summary>
    /// Validates that the template is not blocked.
    /// </summary>
    procedure CheckBlocked()
    begin
        if Blocked then
            Error('Template %1 is blocked.', Name);
    end;

    /// <summary>
    /// Gets or creates a default batch for this template.
    /// </summary>
    /// <param name="BatchName">The batch name to get or create.</param>
    procedure GetOrCreateBatch(BatchName: Code[10])
    var
        BudgetJnlBatch: Record NGT_BudgetJournalBatch;
    begin
        if not BudgetJnlBatch.Get(Name, BatchName) then begin
            BudgetJnlBatch.Init();
            BudgetJnlBatch."Journal Template Name" := Name;
            BudgetJnlBatch.Name := BatchName;
            BudgetJnlBatch.Description := BatchName;
            BudgetJnlBatch.Insert(true);
        end;
    end;
}
