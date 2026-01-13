/// <summary>
/// Utility codeunit for working with dimension sets in budget control.
/// Provides methods to extract dimension values from dimension set IDs.
/// </summary>
codeunit 64601 NGT_BudgetDimensionUtility
{
    Access = Public;

    #region Public Methods

    /// <summary>
    /// Gets the dimension value code for a specific dimension from a dimension set.
    /// </summary>
    /// <param name="DimensionSetID">The dimension set ID to look up.</param>
    /// <param name="DimensionCode">The dimension code to find the value for.</param>
    /// <returns>The dimension value code, or blank if not found.</returns>
    procedure GetDimensionValue(DimensionSetID: Integer; DimensionCode: Code[20]): Code[20]
    var
        DimensionSetEntry: Record "Dimension Set Entry";
    begin
        if DimensionSetID = 0 then
            exit('');

        if DimensionCode = '' then
            exit('');

        DimensionSetEntry.SetRange("Dimension Set ID", DimensionSetID);
        DimensionSetEntry.SetRange("Dimension Code", DimensionCode);
        if DimensionSetEntry.FindFirst() then
            exit(DimensionSetEntry."Dimension Value Code");

        exit('');
    end;

    /// <summary>
    /// Gets dimension value for a budget control dimension by index (1-6).
    /// </summary>
    /// <param name="DimensionIndex">The dimension index (1-6).</param>
    /// <param name="DimensionSetID">The dimension set ID to look up.</param>
    /// <returns>The dimension value code, or blank if not configured or found.</returns>
    procedure GetBudgetDimensionValue(DimensionIndex: Integer; DimensionSetID: Integer): Code[20]
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimCode: Code[20];
    begin
        BudgetControlSetup.GetSetup();

        if BudgetControlSetup."Ignore Dimension For Budget" then
            exit('');

        DimCode := BudgetControlSetup.GetBudgetDimension(DimensionIndex);

        if DimCode = '' then
            exit('');

        exit(GetDimensionValue(DimensionSetID, DimCode));
    end;

    /// <summary>
    /// Builds a dimension filter for budget lookup based on configured budget control dimensions.
    /// </summary>
    /// <param name="DimensionSetID">The dimension set ID to extract values from.</param>
    /// <param name="GlobalDim1Filter">Returns the filter for Global Dimension 1.</param>
    /// <param name="GlobalDim2Filter">Returns the filter for Global Dimension 2.</param>
    procedure BuildBudgetDimensionFilters(DimensionSetID: Integer; var GlobalDim1Filter: Code[20]; var GlobalDim2Filter: Code[20])
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        BudgetControlSetup: Record NGT_BudgetControlSetup;
    begin
        GlobalDim1Filter := '';
        GlobalDim2Filter := '';

        if DimensionSetID = 0 then
            exit;

        BudgetControlSetup.GetSetup();

        if BudgetControlSetup."Ignore Dimension For Budget" then
            exit;

        GeneralLedgerSetup.Get();

        if GeneralLedgerSetup."Global Dimension 1 Code" <> '' then
            GlobalDim1Filter := GetDimensionValue(DimensionSetID, GeneralLedgerSetup."Global Dimension 1 Code");

        if GeneralLedgerSetup."Global Dimension 2 Code" <> '' then
            GlobalDim2Filter := GetDimensionValue(DimensionSetID, GeneralLedgerSetup."Global Dimension 2 Code");
    end;

    /// <summary>
    /// Gets all configured budget control dimension values from a dimension set.
    /// </summary>
    /// <param name="DimensionSetID">The dimension set ID to look up.</param>
    /// <param name="DimValues">Returns a dictionary of dimension code to dimension value.</param>
    procedure GetAllBudgetDimensionValues(DimensionSetID: Integer; var DimValues: Dictionary of [Code[20], Code[20]])
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimCode: Code[20];
        DimValue: Code[20];
        i: Integer;
    begin
        Clear(DimValues);

        BudgetControlSetup.GetSetup();

        if BudgetControlSetup."Ignore Dimension For Budget" then
            exit;

        for i := 1 to 6 do begin
            DimCode := BudgetControlSetup.GetBudgetDimension(i);
            if DimCode <> '' then begin
                DimValue := GetDimensionValue(DimensionSetID, DimCode);
                if DimValue <> '' then
                    DimValues.Add(DimCode, DimValue);
            end;
        end;
    end;

    /// <summary>
    /// Checks if a specific dimension is configured for budget control.
    /// </summary>
    /// <param name="DimensionCode">The dimension code to check.</param>
    /// <returns>True if the dimension is configured; otherwise, false.</returns>
    procedure IsDimensionConfigured(DimensionCode: Code[20]): Boolean
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimList: List of [Code[20]];
    begin
        if DimensionCode = '' then
            exit(false);

        BudgetControlSetup.GetSetup();
        BudgetControlSetup.GetActiveBudgetDimensions(DimList);

        exit(DimList.Contains(DimensionCode));
    end;

    /// <summary>
    /// Gets the count of configured budget control dimensions.
    /// </summary>
    /// <returns>The number of configured dimensions.</returns>
    procedure GetConfiguredDimensionCount(): Integer
    var
        BudgetControlSetup: Record NGT_BudgetControlSetup;
        DimList: List of [Code[20]];
    begin
        BudgetControlSetup.GetSetup();

        if BudgetControlSetup."Ignore Dimension For Budget" then
            exit(0);

        BudgetControlSetup.GetActiveBudgetDimensions(DimList);
        exit(DimList.Count());
    end;

    #endregion

    #region Validation Methods

    /// <summary>
    /// Validates that a dimension code exists.
    /// </summary>
    /// <param name="DimensionCode">The dimension code to validate.</param>
    /// <returns>True if the dimension exists; otherwise, false.</returns>
    procedure DimensionExists(DimensionCode: Code[20]): Boolean
    var
        Dimension: Record Dimension;
    begin
        if DimensionCode = '' then
            exit(false);

        exit(Dimension.Get(DimensionCode));
    end;

    /// <summary>
    /// Validates that a dimension value exists for a dimension.
    /// </summary>
    /// <param name="DimensionCode">The dimension code.</param>
    /// <param name="DimensionValueCode">The dimension value code to validate.</param>
    /// <returns>True if the dimension value exists; otherwise, false.</returns>
    procedure DimensionValueExists(DimensionCode: Code[20]; DimensionValueCode: Code[20]): Boolean
    var
        DimensionValue: Record "Dimension Value";
    begin
        if DimensionCode = '' then
            exit(false);

        if DimensionValueCode = '' then
            exit(false);

        exit(DimensionValue.Get(DimensionCode, DimensionValueCode));
    end;

    #endregion
}
