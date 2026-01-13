/// <summary>
/// Utility codeunit for resolving budget G/L accounts from purchase documents.
/// Uses General Posting Setup and handles Item Category expense account toggle.
/// </summary>
codeunit 64602 NGT_BudgetAccountMapper
{
    Access = Public;

    #region Public Methods

    /// <summary>
    /// Resolves the budget G/L account for a purchase line.
    /// Uses General Posting Setup purchase account with Item Category expense toggle.
    /// </summary>
    /// <param name="PurchaseLine">The purchase line to resolve the account for.</param>
    /// <param name="GLAccountNo">Returns the resolved G/L account number.</param>
    /// <returns>True if a valid budget G/L account was resolved; otherwise, false.</returns>
    procedure ResolveBudgetGLAccount(PurchaseLine: Record "Purchase Line"; var GLAccountNo: Code[20]): Boolean
    begin
        GLAccountNo := '';

        case PurchaseLine.Type of
            PurchaseLine.Type::"G/L Account":
                GLAccountNo := ResolveFromGLAccountLine(PurchaseLine);
            PurchaseLine.Type::Item:
                GLAccountNo := ResolveFromItemLine(PurchaseLine);
            PurchaseLine.Type::"Fixed Asset":
                GLAccountNo := ResolveFromFixedAssetLine(PurchaseLine);
            PurchaseLine.Type::"Charge (Item)":
                GLAccountNo := ResolveFromItemChargeLine(PurchaseLine);
            else
                exit(false);
        end;

        if GLAccountNo = '' then
            exit(false);

        if IsAccountExcludedFromBudget(GLAccountNo) then begin
            GLAccountNo := '';
            exit(false);
        end;

        exit(true);
    end;

    /// <summary>
    /// Gets the purchase account from General Posting Setup.
    /// </summary>
    /// <param name="GenBusPostingGroup">The general business posting group.</param>
    /// <param name="GenProdPostingGroup">The general product posting group.</param>
    /// <returns>The purchase account number, or blank if not found.</returns>
    procedure GetPurchaseAccount(GenBusPostingGroup: Code[20]; GenProdPostingGroup: Code[20]): Code[20]
    var
        GeneralPostingSetup: Record "General Posting Setup";
    begin
        if not GeneralPostingSetup.Get(GenBusPostingGroup, GenProdPostingGroup) then
            exit('');

        exit(GeneralPostingSetup."Purch. Account");
    end;

    /// <summary>
    /// Gets the inventory adjustment account for an item based on posting groups.
    /// Used when Item Category expense toggle is enabled.
    /// </summary>
    /// <param name="GenBusPostingGroup">The general business posting group.</param>
    /// <param name="GenProdPostingGroup">The general product posting group.</param>
    /// <param name="InventoryPostingGroup">The inventory posting group.</param>
    /// <param name="LocationCode">The location code.</param>
    /// <returns>The inventory adjustment account number, or blank if not found.</returns>
    procedure GetInvAdjustmentAccount(GenBusPostingGroup: Code[20]; GenProdPostingGroup: Code[20]; InventoryPostingGroup: Code[20]; LocationCode: Code[10]): Code[20]
    var
        InventoryPostingSetup: Record "Inventory Posting Setup";
        GeneralPostingSetup: Record "General Posting Setup";
    begin
        // Try Inventory Posting Setup first - use Inventory Account
        if InventoryPostingSetup.Get(LocationCode, InventoryPostingGroup) then
            if InventoryPostingSetup."Inventory Account" <> '' then
                exit(InventoryPostingSetup."Inventory Account");

        // Fallback to General Posting Setup COGS account
        if GeneralPostingSetup.Get(GenBusPostingGroup, GenProdPostingGroup) then
            exit(GeneralPostingSetup."COGS Account");

        exit('');
    end;

    /// <summary>
    /// Checks if a G/L account is excluded from budget control.
    /// </summary>
    /// <param name="GLAccountNo">The G/L account number to check.</param>
    /// <returns>True if the account is excluded; otherwise, false.</returns>
    procedure IsAccountExcludedFromBudget(GLAccountNo: Code[20]): Boolean
    var
        GLAccount: Record "G/L Account";
    begin
        if GLAccountNo = '' then
            exit(true);

        if not GLAccount.Get(GLAccountNo) then
            exit(true);

        // Check if account is a heading or begin/end-total
        if GLAccount."Account Type" <> GLAccount."Account Type"::Posting then
            exit(true);

        // Check if account is blocked
        if GLAccount.Blocked then
            exit(true);

        // Check custom exclude field (if extended)
        exit(IsAccountMarkedExclude(GLAccount));
    end;

    /// <summary>
    /// Validates that posting setup exists for the given posting groups.
    /// </summary>
    /// <param name="GenBusPostingGroup">The general business posting group.</param>
    /// <param name="GenProdPostingGroup">The general product posting group.</param>
    /// <returns>True if setup exists; otherwise, false.</returns>
    procedure PostingSetupExists(GenBusPostingGroup: Code[20]; GenProdPostingGroup: Code[20]): Boolean
    var
        GeneralPostingSetup: Record "General Posting Setup";
    begin
        exit(GeneralPostingSetup.Get(GenBusPostingGroup, GenProdPostingGroup));
    end;

    #endregion

    #region Line Type Resolvers

    local procedure ResolveFromGLAccountLine(PurchaseLine: Record "Purchase Line"): Code[20]
    begin
        // For G/L Account lines, use the account directly
        exit(PurchaseLine."No.");
    end;

    local procedure ResolveFromItemLine(PurchaseLine: Record "Purchase Line"): Code[20]
    var
        Item: Record Item;
        UseInventoryAdjustment: Boolean;
        OverrideAccount: Code[20];
    begin
        if not Item.Get(PurchaseLine."No.") then
            exit('');

        // Check for Item Category budget G/L account override first
        OverrideAccount := GetItemCategoryBudgetAccount(Item."Item Category Code");
        if OverrideAccount <> '' then
            exit(OverrideAccount);

        // Check if Item Category expense toggle applies
        UseInventoryAdjustment := ShouldUseInvAdjustmentAccount(Item);

        if UseInventoryAdjustment then
            exit(GetInvAdjustmentAccount(
                PurchaseLine."Gen. Bus. Posting Group",
                PurchaseLine."Gen. Prod. Posting Group",
                Item."Inventory Posting Group",
                PurchaseLine."Location Code"))
        else
            exit(GetPurchaseAccount(
                PurchaseLine."Gen. Bus. Posting Group",
                PurchaseLine."Gen. Prod. Posting Group"));
    end;

    local procedure ResolveFromFixedAssetLine(PurchaseLine: Record "Purchase Line"): Code[20]
    var
        FAPostingGroup: Record "FA Posting Group";
        FixedAsset: Record "Fixed Asset";
        FADepreciationBook: Record "FA Depreciation Book";
    begin
        if not FixedAsset.Get(PurchaseLine."No.") then
            exit('');

        // Get default depreciation book
        FADepreciationBook.SetRange("FA No.", FixedAsset."No.");
        if not FADepreciationBook.FindFirst() then
            exit('');

        if not FAPostingGroup.Get(FADepreciationBook."FA Posting Group") then
            exit('');

        exit(FAPostingGroup."Acquisition Cost Account");
    end;

    local procedure ResolveFromItemChargeLine(PurchaseLine: Record "Purchase Line"): Code[20]
    begin
        // Item charges use standard purchase account
        exit(GetPurchaseAccount(
            PurchaseLine."Gen. Bus. Posting Group",
            PurchaseLine."Gen. Prod. Posting Group"));
    end;

    #endregion

    #region Item Category Expense Toggle

    local procedure ShouldUseInvAdjustmentAccount(Item: Record Item): Boolean
    var
        ItemCategory: Record "Item Category";
    begin
        // Non-inventory items don't use inventory adjustment
        if Item.Type <> Item.Type::Inventory then
            exit(false);

        // Check Item Category for expense toggle
        if Item."Item Category Code" = '' then
            exit(false);

        if not ItemCategory.Get(Item."Item Category Code") then
            exit(false);

        // Check if Item Category has expense account flag
        exit(IsItemCategoryExpenseType(ItemCategory));
    end;

    local procedure IsItemCategoryExpenseType(ItemCategory: Record "Item Category"): Boolean
    begin
        // Check custom Expense Category field on Item Category
        exit(ItemCategory."NGT Expense Category");
    end;

    /// <summary>
    /// Gets the budget G/L account override from Item Category if specified.
    /// </summary>
    /// <param name="ItemCategoryCode">The item category code.</param>
    /// <returns>The override G/L account, or blank if not specified.</returns>
    procedure GetItemCategoryBudgetAccount(ItemCategoryCode: Code[20]): Code[20]
    var
        ItemCategory: Record "Item Category";
    begin
        if ItemCategoryCode = '' then
            exit('');

        if not ItemCategory.Get(ItemCategoryCode) then
            exit('');

        exit(ItemCategory."NGT Budget G/L Account");
    end;

    #endregion

    #region Account Exclusion

    local procedure IsAccountMarkedExclude(GLAccount: Record "G/L Account"): Boolean
    begin
        // Check custom Disable Budget Check field on G/L Account
        exit(GLAccount."NGT Disable Budget Check");
    end;

    #endregion
}
