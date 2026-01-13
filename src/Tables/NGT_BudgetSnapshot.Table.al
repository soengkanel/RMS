/// <summary>
/// Buffer table to hold budget snapshot calculations.
/// Used to return comprehensive budget status for validation.
/// </summary>
table 64202 NGT_BudgetSnapshot
{
    Caption = 'Budget Snapshot';
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
        }
        field(10; "G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.';
            DataClassification = CustomerContent;
        }
        field(11; "Budget Name"; Code[10])
        {
            Caption = 'Budget Name';
            DataClassification = CustomerContent;
        }
        field(12; "Period Start"; Date)
        {
            Caption = 'Period Start';
            DataClassification = CustomerContent;
        }
        field(13; "Period End"; Date)
        {
            Caption = 'Period End';
            DataClassification = CustomerContent;
        }
        field(20; "Global Dimension 1 Code"; Code[20])
        {
            Caption = 'Global Dimension 1 Code';
            DataClassification = CustomerContent;
        }
        field(21; "Global Dimension 2 Code"; Code[20])
        {
            Caption = 'Global Dimension 2 Code';
            DataClassification = CustomerContent;
        }
        field(30; "Allocated Amount"; Decimal)
        {
            Caption = 'Allocated Amount';
            DataClassification = CustomerContent;
        }
        field(31; "Pre-Encumbrance Amount"; Decimal)
        {
            Caption = 'Pre-Encumbrance Amount';
            DataClassification = CustomerContent;
        }
        field(32; "Encumbrance Amount"; Decimal)
        {
            Caption = 'Encumbrance Amount';
            DataClassification = CustomerContent;
        }
        field(33; "Adjustment Amount"; Decimal)
        {
            Caption = 'Adjustment Amount';
            DataClassification = CustomerContent;
        }
        field(34; "Consumed Amount"; Decimal)
        {
            Caption = 'Consumed Amount';
            DataClassification = CustomerContent;
        }
        field(35; "Carry Forward Amount"; Decimal)
        {
            Caption = 'Carry Forward Amount';
            DataClassification = CustomerContent;
        }
        field(40; "Available Amount"; Decimal)
        {
            Caption = 'Available Amount';
            DataClassification = CustomerContent;
        }
        field(41; "Requested Amount"; Decimal)
        {
            Caption = 'Requested Amount';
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
        field(60; "Include Pre-Encumbrance"; Boolean)
        {
            Caption = 'Include Pre-Encumbrance';
            DataClassification = CustomerContent;
        }
        field(61; "Include Encumbrance"; Boolean)
        {
            Caption = 'Include Encumbrance';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Account; "G/L Account No.", "Period Start", "Period End")
        {
        }
    }

    #region Public Methods

    /// <summary>
    /// Calculates the available budget amount based on allocated and committed amounts.
    /// </summary>
    procedure CalculateAvailable()
    begin
        "Available Amount" := "Allocated Amount"
            + "Carry Forward Amount"
            + "Adjustment Amount"
            - "Pre-Encumbrance Amount"
            - "Encumbrance Amount"
            - "Consumed Amount";
    end;

    /// <summary>
    /// Checks if the requested amount exceeds the available budget.
    /// </summary>
    /// <returns>True if budget is exceeded; otherwise, false.</returns>
    procedure IsBudgetExceeded(): Boolean
    begin
        exit("Requested Amount" > "Available Amount");
    end;

    /// <summary>
    /// Gets the total committed amount (Pre-Encumbrance + Encumbrance).
    /// </summary>
    /// <returns>The total committed amount.</returns>
    procedure GetTotalCommitted(): Decimal
    begin
        exit("Pre-Encumbrance Amount" + "Encumbrance Amount");
    end;

    /// <summary>
    /// Gets the budget utilization percentage.
    /// </summary>
    /// <returns>The utilization percentage (0-100+).</returns>
    procedure GetUtilizationPercent(): Decimal
    var
        TotalBudget: Decimal;
    begin
        TotalBudget := "Allocated Amount" + "Carry Forward Amount" + "Adjustment Amount";
        if TotalBudget = 0 then
            exit(0);

        exit(Round(("Pre-Encumbrance Amount" + "Encumbrance Amount" + "Consumed Amount") / TotalBudget * 100, 0.01));
    end;

    #endregion
}
