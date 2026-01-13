/// <summary>
/// Single-record setup table for Budget Control configuration.
/// </summary>
table 64200 NGT_BudgetControlSetup
{
    Caption = 'Budget Control Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }

        #region General
        field(10; "Enable Budget Control"; Boolean)
        {
            Caption = 'Enable Budget Control';
            DataClassification = CustomerContent;
        }
        field(11; "Ignore Dimension For Budget"; Boolean)
        {
            Caption = 'Ignore Dimension For Budget';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                if "Ignore Dimension For Budget" then
                    ClearDimensionCodes();
            end;
        }
        field(12; "Budget Control Interval"; Enum NGT_BudgetInterval)
        {
            Caption = 'Budget Control Interval';
            DataClassification = CustomerContent;
        }
        field(13; "Budget Failure Severity"; Enum NGT_BudgetExceedAction)
        {
            Caption = 'Budget Control Failure Severity';
            DataClassification = CustomerContent;
        }
        field(14; "Budget Carry Forward"; Boolean)
        {
            Caption = 'Budget Carry forward';
            DataClassification = CustomerContent;
        }
        field(15; "G/L Budget Name"; Code[10])
        {
            Caption = 'Budget Name';
            DataClassification = CustomerContent;
            TableRelation = "G/L Budget Name".Name;

            trigger OnValidate()
            begin
                if "G/L Budget Name" <> '' then
                    ValidateGLBudgetExists("G/L Budget Name");
            end;
        }
        #endregion

        #region Dimensions
        field(20; "Budget Control Dim 1"; Code[20])
        {
            Caption = 'Budget Control Dim 1';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 1", 1);
            end;
        }
        field(21; "Budget Control Dim 2"; Code[20])
        {
            Caption = 'Budget Control Dim 2';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 2", 2);
            end;
        }
        field(22; "Budget Control Dim 3"; Code[20])
        {
            Caption = 'Budget Control Dim 3';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 3", 3);
            end;
        }
        field(23; "Budget Control Dim 4"; Code[20])
        {
            Caption = 'Budget Control Dim 4';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 4", 4);
            end;
        }
        field(24; "Budget Control Dim 5"; Code[20])
        {
            Caption = 'Budget Control Dim 5';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 5", 5);
            end;
        }
        field(25; "Budget Control Dim 6"; Code[20])
        {
            Caption = 'Budget Control Dim 6';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                ValidateDimensionCode("Budget Control Dim 6", 6);
            end;
        }
        #endregion

        #region Controls
        field(30; "Control Purchase Invoice"; Boolean)
        {
            Caption = 'Budget Control on Purchase Invoice';
            DataClassification = CustomerContent;
        }
        field(31; "Control Purchase Credit Memo"; Boolean)
        {
            Caption = 'Budget Control on Purchase Credit Memo';
            DataClassification = CustomerContent;
        }
        field(32; "Control Purchase Return Order"; Boolean)
        {
            Caption = 'Budget Control on Purchase Return Order';
            DataClassification = CustomerContent;
        }
        field(33; "Purch. Control Effective From"; Date)
        {
            Caption = 'Purchase Docs. Control Effective From';
            DataClassification = CustomerContent;
        }
        field(34; "Auto Budget Code Selection"; Boolean)
        {
            Caption = 'Enable Auto Budget Code Selection';
            DataClassification = CustomerContent;
        }
        field(35; "Control Purchase Quote"; Boolean)
        {
            Caption = 'Budget Control on Purchase Quote';
            DataClassification = CustomerContent;
        }
        field(36; "Control Purchase Requisition"; Boolean)
        {
            Caption = 'Budget Control on Purchase Requisition';
            DataClassification = CustomerContent;
        }
        field(37; "Control G/L Journal"; Boolean)
        {
            Caption = 'Budget Control on G/L Journal';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(38; "Track Pre-Encumbrance"; Boolean)
        {
            Caption = 'Track Pre-Encumbrance';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if not "Track Pre-Encumbrance" then
                    "Control Purchase Requisition" := false;
            end;
        }
        #endregion

        #region Enforce Restrictions
        field(40; "Ensure Budget Entries Sync"; Boolean)
        {
            Caption = 'Ensure item Budget entries are in Sync';
            DataClassification = CustomerContent;
        }
        #endregion

        #region Reporting
        field(50; "Report Carry Forward"; Boolean)
        {
            Caption = 'Budget Carry forward';
            DataClassification = CustomerContent;
        }
        #endregion

        #region Legacy - Keep for backward compatibility
        field(100; "Budget Exceed Action"; Enum NGT_BudgetExceedAction)
        {
            Caption = 'Budget Exceed Action';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Use Budget Failure Severity instead';
        }
        field(101; "Check Pre-Encumbrance"; Boolean)
        {
            Caption = 'Check Pre-Encumbrance';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Functionality consolidated into budget control checks';
        }
        field(102; "Check Encumbrance"; Boolean)
        {
            Caption = 'Check Encumbrance';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Functionality consolidated into budget control checks';
        }
        field(103; "Block on Budget Exceed"; Boolean)
        {
            Caption = 'Block on Budget Exceed';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Use Budget Failure Severity instead';
        }
        field(104; "Budget Interval"; Enum NGT_BudgetInterval)
        {
            Caption = 'Budget Interval';
            DataClassification = CustomerContent;
            ObsoleteState = Pending;
            ObsoleteReason = 'Use Budget Control Interval instead';
        }
        #endregion
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        TestPrimaryKeyIsBlank();
    end;

    trigger OnModify()
    begin
        TestPrimaryKeyIsBlank();
    end;

    var
        PrimaryKeyMustBeBlankErr: Label 'The Primary Key must be blank for the Budget Control Setup record.';
        GLBudgetNotFoundErr: Label 'G/L Budget Name %1 does not exist. Please select a valid budget.', Comment = '%1 = Budget Name';
        DuplicateDimensionErr: Label 'Dimension %1 is already used in another Budget Control Dimension field.', Comment = '%1 = Dimension Code';

    #region Public Methods

    /// <summary>
    /// Gets the singleton setup record. Creates it if it does not exist.
    /// </summary>
    procedure GetSetup()
    begin
        if not Get() then begin
            Init();
            Insert(true);
        end;
    end;

    /// <summary>
    /// Checks if budget control is enabled in setup.
    /// </summary>
    /// <returns>True if budget control is enabled; otherwise, false.</returns>
    procedure IsBudgetControlEnabled(): Boolean
    begin
        GetSetup();
        exit("Enable Budget Control");
    end;

    /// <summary>
    /// Gets the budget control dimension code by index (1-6).
    /// </summary>
    /// <param name="Index">The dimension index (1-6).</param>
    /// <returns>The dimension code for the specified index.</returns>
    procedure GetBudgetDimension(Index: Integer): Code[20]
    begin
        case Index of
            1:
                exit("Budget Control Dim 1");
            2:
                exit("Budget Control Dim 2");
            3:
                exit("Budget Control Dim 3");
            4:
                exit("Budget Control Dim 4");
            5:
                exit("Budget Control Dim 5");
            6:
                exit("Budget Control Dim 6");
            else
                exit('');
        end;
    end;

    /// <summary>
    /// Gets all active budget control dimensions as a list.
    /// </summary>
    /// <param name="DimensionList">Returns list of active dimension codes.</param>
    procedure GetActiveBudgetDimensions(var DimensionList: List of [Code[20]])
    var
        i: Integer;
        DimCode: Code[20];
    begin
        Clear(DimensionList);

        if "Ignore Dimension For Budget" then
            exit;

        for i := 1 to 6 do begin
            DimCode := GetBudgetDimension(i);
            if DimCode <> '' then
                DimensionList.Add(DimCode);
        end;
    end;

    /// <summary>
    /// Checks if a document type is enabled for budget control.
    /// </summary>
    /// <param name="DocumentType">The purchase document type.</param>
    /// <returns>True if budget control is enabled for this document type.</returns>
    procedure IsDocumentTypeEnabled(DocumentType: Enum "Purchase Document Type"): Boolean
    begin
        case DocumentType of
            "Purchase Document Type"::Quote:
                exit("Control Purchase Quote");
            "Purchase Document Type"::Order:
                exit(true); // Orders always controlled when budget control is enabled
            "Purchase Document Type"::Invoice:
                exit("Control Purchase Invoice");
            "Purchase Document Type"::"Credit Memo":
                exit("Control Purchase Credit Memo");
            "Purchase Document Type"::"Return Order":
                exit("Control Purchase Return Order");
            "Purchase Document Type"::"Blanket Order":
                exit(true); // Blanket orders controlled like regular orders
            else
                exit(false);
        end;
    end;

    /// <summary>
    /// Checks if G/L Journal budget control is enabled.
    /// </summary>
    /// <returns>True if G/L Journal budget control is enabled.</returns>
    procedure IsGLJournalControlEnabled(): Boolean
    begin
        GetSetup();
        exit("Enable Budget Control" and "Control G/L Journal");
    end;

    /// <summary>
    /// Checks if Purchase Requisition budget control is enabled.
    /// </summary>
    /// <returns>True if requisition control is enabled.</returns>
    procedure IsRequisitionControlEnabled(): Boolean
    begin
        GetSetup();
        exit("Enable Budget Control" and "Track Pre-Encumbrance" and "Control Purchase Requisition");
    end;

    /// <summary>
    /// Checks if purchase document control is effective based on date.
    /// </summary>
    /// <param name="PostingDate">The posting date to check.</param>
    /// <returns>True if budget control should be applied.</returns>
    procedure IsPurchaseControlEffective(PostingDate: Date): Boolean
    begin
        if "Purch. Control Effective From" = 0D then
            exit(true);

        exit(PostingDate >= "Purch. Control Effective From");
    end;

    #endregion

    #region Private Helpers

    local procedure TestPrimaryKeyIsBlank()
    begin
        if "Primary Key" <> '' then
            Error(PrimaryKeyMustBeBlankErr);
    end;

    local procedure ValidateGLBudgetExists(BudgetName: Code[10])
    var
        GLBudgetName: Record "G/L Budget Name";
    begin
        if not GLBudgetName.Get(BudgetName) then
            Error(GLBudgetNotFoundErr, BudgetName);
    end;

    local procedure ValidateDimensionCode(DimCode: Code[20]; CurrentIndex: Integer)
    var
        i: Integer;
        ExistingDimCode: Code[20];
    begin
        if DimCode = '' then
            exit;

        // Check for duplicates
        for i := 1 to 6 do begin
            if i <> CurrentIndex then begin
                ExistingDimCode := GetBudgetDimension(i);
                if (ExistingDimCode <> '') and (ExistingDimCode = DimCode) then
                    Error(DuplicateDimensionErr, DimCode);
            end;
        end;
    end;

    local procedure ClearDimensionCodes()
    begin
        "Budget Control Dim 1" := '';
        "Budget Control Dim 2" := '';
        "Budget Control Dim 3" := '';
        "Budget Control Dim 4" := '';
        "Budget Control Dim 5" := '';
        "Budget Control Dim 6" := '';
    end;

    #endregion
}
