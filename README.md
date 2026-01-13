# NGT Budget Control Extension

Business Central extension for budget control and management.

---

## Coding Standards

This document outlines the coding standards for the **NGTBudgetControl** project to maintain consistency and readability.

---

## 1. Project Structure

```
NGTBudgetControl/
└── src/
    ├── Codeunits/
    │   ├── Events/
    │   │   └── NGT_BudgetPostingEvents.Codeunit.al
    │   └── Helpers/
    │       └── NGT_BudgetHelper.Codeunit.al
    ├── Enums/
    │   └── NGT_BudgetStatus.Enum.al
    ├── Extensions/
    │   ├── Pages/
    │   │   └── NGT_GLAccountCardExt.PageExtension.al
    │   └── Tables/
    │       └── NGT_GLAccountExt.TableExtension.al
    ├── Pages/
    │   ├── NGT_BudgetEntryList.Page.al
    │   └── NGT_BudgetSetup.Page.al
    ├── PermissionSets/
    │   └── NGT_BudgetAdmin.PermissionSet.al
    ├── Reports/
    │   └── Layouts/
    │       ├── Excel/
    │       ├── RDLC/
    │       └── Word/
    └── Tables/
        └── NGT_BudgetEntry.Table.al
```

---

## 2. Naming Conventions

| Element | Convention | Example |
|---------|------------|---------|
| Object Prefix | `NGT_` | `NGT_BudgetEntry` |
| File/Object Names | PascalCase | `NGT_BudgetHelper.Codeunit.al` |
| File = Object Name | Must match exactly | Object `NGT_BudgetEntry` → File `NGT_BudgetEntry.Table.al` |
| Helper Codeunits | Suffix with `Helper` or `Utility` | `NGT_BudgetHelper` |
| Event Codeunits | Suffix with `Events` or `EventMgmt` | `NGT_BudgetPostingEvents` |

---

## 3. Codeunits

- **Naming:** Reflect purpose clearly (`NGT_BudgetValidation`, `NGT_BudgetPosting`).
- **Access:** Use `local procedure` for private helpers.
- **Structure:** Use `#region` blocks to group related procedures.
- **Single Responsibility:** Each codeunit should have one clear purpose.

```al
codeunit 50100 NGT_BudgetHelper {
    Access = Public;

    #region Public Methods
    /// <summary>
    /// Calculates the remaining budget for the specified G/L Account.
    /// </summary>
    /// <param name="GLAccountNo">The G/L Account number.</param>
    /// <returns>The remaining budget amount.</returns>
    procedure CalculateRemainingBudget(GLAccountNo: Code[20]): Decimal {
        // Implementation
    }
    #endregion

    #region Private Helpers
    local procedure GetBudgetAmount(GLAccountNo: Code[20]): Decimal {
        // Implementation
    }
    #endregion
}
```

---

## 4. Event Subscribers

- **No base object modifications** - use event subscribers only.
- **Naming:** Prefix event triggers with `On` (e.g., `OnBeforePostGenJnlLine`).
- **Location:** Store in `src/Codeunits/Events/`.

```al
codeunit 50101 NGT_BudgetPostingEvents {
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforePostGenJnlLine', '', false, false)]
    local procedure OnBeforePostGenJnlLine(var GenJournalLine: Record "Gen. Journal Line") {
        // Budget validation logic
    }
}
```

---

## 5. Procedures

| Guideline | Description |
|-----------|-------------|
| Action-based names | `CalculateTotalAmount`, `ValidateBudget`, `GetRemainingBalance` |
| XML Documentation | Required for all public procedures |
| Error messages | Descriptive and actionable |
| Parameters | Use meaningful names, avoid abbreviations |

**Error Message Example:**
```al
if RemainingBudget < Amount then
    Error('Budget exceeded for G/L Account %1. Remaining: %2, Requested: %3. Please adjust the amount or request budget approval.',
        GLAccountNo, RemainingBudget, Amount);
```

---

## 6. Documentation

- **XML documentation** required for all public procedures.
- **Inline comments** only for complex logic.
- **Self-documenting code** preferred over excessive comments.

```al
/// <summary>
/// Validates that sufficient budget exists for the posting.
/// </summary>
/// <param name="GLAccountNo">The G/L Account to validate.</param>
/// <param name="Amount">The amount to be posted.</param>
/// <param name="PostingDate">The posting date for budget period lookup.</param>
/// <returns>True if budget is sufficient; otherwise, false.</returns>
procedure ValidateBudget(GLAccountNo: Code[20]; Amount: Decimal; PostingDate: Date): Boolean {
    // Implementation
}
```

---

## 7. Formatting

| Rule | Standard |
|------|----------|
| Indentation | 4 spaces per level |
| Braces | Same line as statements |
| Line length | Max 120 characters |
| Blank lines | One between procedures, two between regions |

```al
procedure ProcessBudgetEntry(var BudgetEntry: Record NGT_BudgetEntry) {
    if not BudgetEntry.IsValid() then
        exit;

    BudgetEntry.Validate(Status, BudgetEntry.Status::Approved);
    BudgetEntry.Modify(true);
}
```

---

## 8. Tables

- Define primary keys first.
- Group related fields together.
- Use field groups for DropDown and Brick layouts.
- Include audit fields (CreatedBy, CreatedAt, ModifiedBy, ModifiedAt) where appropriate.

---

## 9. Permission Sets

- Store in `src/PermissionSets/`.
- Use clear, role-based names (`NGT_BudgetAdmin`, `NGT_BudgetViewer`).
- Follow least privilege principle.
- Document permission scope in XML comments.

---

## 10. Performance Best Practices

| Practice | Description |
|----------|-------------|
| Use Keys | Define and use appropriate keys for filtering |
| SetLoadFields | Load only required fields when reading records |
| Avoid loops | Minimize nested loops; use bulk operations |
| FindSet vs Find | Use `FindSet` for iteration, `Find('-')` for single record |
| Filters | Apply filters before `FindSet` to reduce dataset |

```al
// Good - Uses key and loads only needed fields
BudgetEntry.SetCurrentKey(GLAccountNo, PostingDate);
BudgetEntry.SetRange(GLAccountNo, AccountNo);
BudgetEntry.SetRange(PostingDate, StartDate, EndDate);
BudgetEntry.SetLoadFields(Amount, Status);
if BudgetEntry.FindSet() then
    repeat
        TotalAmount += BudgetEntry.Amount;
    until BudgetEntry.Next() = 0;
```

---

## 11. Testing

- Create test codeunits for critical business logic.
- Use meaningful test procedure names describing the scenario.
- Follow Arrange-Act-Assert pattern.

---

## Quick Reference

```
Object Types & File Suffixes:
├── Table          → .Table.al
├── TableExtension → .TableExtension.al
├── Page           → .Page.al
├── PageExtension  → .PageExtension.al
├── Codeunit       → .Codeunit.al
├── Report         → .Report.al
├── Enum           → .Enum.al
├── EnumExtension  → .EnumExtension.al
├── PermissionSet  → .PermissionSet.al
└── Query          → .Query.al
```
