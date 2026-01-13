# Gap Analysis: Standard BC G/L Budget vs NGT Budget Control Extension

## Executive Summary

This document provides a comprehensive gap analysis between Microsoft Dynamics 365 Business Central's standard G/L Budget functionality and the NGT Budget Control Extension. The extension addresses critical gaps in budget enforcement, commitment tracking, and real-time validation that are not available in the standard product.

---

## 1. Budget Setup & Configuration

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Create Budget | Yes | Uses BC's budget | - |
| Budget Name Selection | Yes | Yes (linked to setup) | - |
| Enable/Disable Control | No | Yes | Users can toggle budget enforcement on/off |
| Validation Interval | No (manual) | Monthly/Quarterly/Yearly | Automatic period-based validation |
| Dimension Filtering | 4 Budget Dimensions | 6 Budget Dimensions | Extended dimension support |
| Document Type Control | No | Per document type toggles | Granular control over which documents are validated |
| Effective Date | No | Yes | Budget control activates from specific date |
| Failure Behavior | No | Error/Warning modes | Choose to block or warn on budget exceed |

### Standard BC Limitations
- No ability to enforce budget compliance automatically
- No configuration for which documents should be controlled
- No option to set validation intervals

### Extension Solution
- Centralized setup page with all configuration options
- Document-specific toggles (Purchase Invoice, Credit Memo, Return Order)
- Configurable enforcement levels (Error vs Warning)

---

## 2. Budget Tracking & Commitment Accounting

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Allocated Budget | Yes | Yes (reads from BC) | - |
| Pre-Encumbrance | No | Yes | Track funds reserved from requisitions |
| Encumbrance | No | Yes | Track funds reserved from purchase orders |
| Consumed/Actual | No (separate in G/L) | Yes | Track posted/expensed amounts |
| Available Balance | Manual calculation | Real-time calculation | Automatic: Allocated - Encumbrance - Consumed |
| Commitment Entries | No | Yes | Detailed tracking of all budget commitments |

### Standard BC Limitations
- Budget is informational only - no commitment tracking
- No visibility into funds reserved by open purchase orders
- Users must manually compare budget vs actuals in separate reports
- No real-time available balance calculation

### Extension Solution
```
Available Budget = Allocated Amount
                 + Carry Forward Amount
                 - Pre-Encumbrance Amount
                 - Encumbrance Amount
                 - Consumed Amount
```

**Commitment Entry Types:**
| Type | Source | Description |
|------|--------|-------------|
| Pre-Encumbrance | Purchase Requisitions | Early-stage fund reservation |
| Encumbrance | Released Purchase Orders | Committed funds not yet invoiced |
| Consumption | Posted Invoices/Journals | Actual expenses recorded |

---

## 3. Budget Validation & Enforcement

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Validate on Release | No | Yes | Automatic validation when releasing documents |
| Validate on Approval | No | Yes | Validation during approval workflow |
| Validate on Posting | No | Yes | Final validation before posting |
| Block Insufficient Budget | No | Yes | Prevent transactions exceeding budget |
| Warning Mode | No | Yes | Allow with warning instead of blocking |
| Validation Log | No | Yes | Audit trail of all budget validations |
| Line-Level Status | No | Yes | Per-line budget check status |

### Standard BC Limitations
- Budget figures are purely informational
- No automatic validation at any transaction stage
- Users can post transactions regardless of budget availability
- No audit trail of budget checks

### Extension Solution
- Event subscribers trigger validation at key document stages
- Configurable response: Error (block) or Warning (allow with message)
- Complete validation log for audit purposes
- Visual indicators on document lines showing budget status

**Validation Results:**
| Status | Description | Color |
|--------|-------------|-------|
| Passed | Sufficient budget available | Green |
| Warning | Budget exceeded but allowed | Yellow |
| Failed | Budget exceeded and blocked | Red |
| Skipped | Validation not applicable | Gray |
| Pending | Not yet validated | Standard |

---

## 4. Supported Document Types

| Document Type | Standard BC | NGT Extension | Commitment Type |
|---------------|-------------|---------------|-----------------|
| Purchase Requisition | Not available | Custom document | Pre-Encumbrance |
| Purchase Quote | Available | Budget validation | Informational |
| Purchase Order | Available | Budget validation | Encumbrance |
| Blanket Purchase Order | Available | Budget validation | Encumbrance |
| Purchase Invoice | Available | Budget validation | Consumption |
| Purchase Credit Memo | Available | Budget validation | Consumption (reversal) |
| Purchase Return Order | Available | Budget validation | Consumption (reversal) |
| G/L Journal | Available | Budget validation | Consumption |

### Budget Control Flow by Document Type

```
+---------------------------------------------------------------------+
|                    PRE-ENCUMBRANCE STAGE                            |
|  Purchase Requisition -> Approved -> Pre-Encumbrance Entry Created  |
|  (Estimated funds reserved before formal PO)                        |
+---------------------------------------------------------------------+
                              |
                              v Convert to PO
+---------------------------------------------------------------------+
|                    ENCUMBRANCE STAGE                                |
|  Purchase Quote -> Purchase Order -> Released -> Encumbrance Entry  |
|  (Committed funds for approved purchases)                           |
|  Pre-encumbrance reversed when converted to PO                      |
+---------------------------------------------------------------------+
                              |
                              v Receive & Invoice
+---------------------------------------------------------------------+
|                    CONSUMPTION STAGE                                |
|  Purchase Invoice Posted -> Consumption Entry Created               |
|  G/L Journal Posted -> Consumption Entry Created                    |
|  Encumbrance reversed when invoice posted                           |
+---------------------------------------------------------------------+
```

### Document Type Setup Controls

The extension provides granular control over which document types are subject to budget validation:

| Setup Field | Default | Description |
|-------------|---------|-------------|
| Control Purchase Quote | Off | Enable budget check on quotes |
| Control Purchase Invoice | Off | Enable budget check on direct invoices |
| Control Purchase Credit Memo | Off | Enable budget check on credit memos |
| Control Purchase Return Order | Off | Enable budget check on return orders |
| Control Purchase Requisition | Off | Enable budget check on requisitions |
| Control G/L Journal | On | Enable budget check on journal entries |
| Track Pre-Encumbrance | Off | Enable pre-encumbrance from requisitions |

**Note:** Purchase Orders and Blanket Orders are always controlled when budget control is enabled.

---

## 5. Period Management & Carry Forward

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Budget Periods | Date-based entries | Automatic period detection | - |
| Period Intervals | Manual management | Monthly/Quarterly/Yearly | Automatic period boundaries |
| Carry Forward | No | Yes | Unused budget rolls to next period |
| Budget Date Override | No | Yes | Assign transaction to different period |

### Standard BC Limitations
- Budget entries are date-specific but no automatic period handling
- No mechanism to carry forward unused budget
- Transactions always use posting date for budget period

### Extension Solution
- Automatic period calculation based on configured interval
- Optional carry forward of unused funds
- Budget Date field on purchase lines allows period override
- Report setting for carry forward visibility

---

## 6. Purchase Document Integration

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Budget FactBox | No | Yes | Real-time budget info on documents |
| Budget Status on Lines | No | Yes | Visual status per line |
| Check Budget Action | No | Yes | Manual budget check action |
| Check All Budgets | No | Yes | Batch validation of all lines |
| G/L Account Mapping | No | Yes | Shows mapped budget account |
| Dimension Selection | No | Yes | Override dimensions for validation |

### Standard BC Limitations
- No budget information visible on purchase documents
- No way to check budget before releasing/posting
- No visual indicators of budget status

### Extension Solution
**Budget Statistics FactBox displays:**
- Mapped G/L Account (derived from posting setup)
- Budget Check Period
- Allocated Amount
- Pre-Encumbrance Amount
- Encumbrance Amount
- Amount Used (Invoice)
- Consumed Amount
- Budget Available Amount
- Current Line Amount
- Remaining After This Line

**Supported Documents:**
- Purchase Order
- Purchase Invoice
- Purchase Credit Memo
- Purchase Return Order

---

## 7. Budget Journal Templates & Adjustments

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Direct Budget Edit | Yes | Controlled/Restricted | Standard features disabled |
| Import from Excel | Yes | Controlled/Restricted | Standard features disabled |
| Budget Journal Templates | No | Yes | Template-based journal management |
| Budget Transfer Journal | No | Yes | Move funds between accounts |
| Budget Revision Journal | No | Yes | Adjust budget amounts |
| Reason Code Tracking | No | Yes | Track why budget changed |
| Template Restrictions | No | Yes | Enforce transfer rules per template |
| Batch Management | No | Yes | Hierarchical batch organization |

### Standard BC Limitations
- Anyone with access can edit budget directly
- No audit trail of why budget changed
- No controlled process for budget transfers
- No distinction between initial budget, transfers, and revisions

### Extension Solution

**Budget Journal Template Hierarchy:**
```
Template (Transfer or Revision)
    |
    +-- Batch 1
    |       +-- Line 1
    |       +-- Line 2
    |
    +-- Batch 2
            +-- Line 1
            +-- Line 2
```

**Template Types:**

| Type | Purpose | Key Settings |
|------|---------|--------------|
| Transfer | Move funds between accounts/dimensions | Transfer Restriction, Max Amounts |
| Revision | Increase or decrease budget amounts | Allow Negative Revision |

**Transfer Restrictions:**

| Restriction | Description |
|-------------|-------------|
| None | Any transfer allowed |
| Different G/L Accounts Only | Must transfer between different G/L accounts |
| Same G/L - Different Dimensions | Must keep same G/L but change dimensions |

**Template Settings:**
| Setting | Description |
|---------|-------------|
| Transfer Restriction | Controls what transfers are allowed |
| Allow Negative Revision | Permits budget decreases |
| Reason Code Mandatory | Requires reason code on all lines |
| Default Reason Code | Pre-populates reason code |
| Require Approval | Enables approval workflow |
| Default Approver User ID | Designated approver |
| Max Line Amount | Maximum amount per journal line |
| Max Batch Amount | Maximum total for batch |

**Batch Override Capabilities:**
- Ignore Template Restriction (for authorized users)
- Override Require Approval
- Override Approver User ID
- Override Max Line Amount
- Override Max Batch Amount
- Restrict to Allowed Users

**Reason Codes:**
| Code | Description |
|------|-------------|
| Original | Initial budget load |
| Transfer | Moved from another account |
| Revision | Budget adjustment |

---

## 8. Approval Workflow Integration

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Approval for Budget Transfers | No | Yes | Multi-step approval before registering |
| Approval for Budget Revisions | No | Yes | Controlled revision process |
| Template-Level Approver | No | Yes | Designated approver per template |
| Batch-Level Override | No | Yes | Override approval settings per batch |
| BC Workflow Integration | N/A | Yes | Full BC Workflow support |
| Approval Status Tracking | No | Yes | Open/Pending/Approved/Rejected/Posted |
| Cancel Approval Request | No | Yes | Requestor can cancel pending |

### Standard BC Limitations
- No approval controls for budget changes
- Anyone with access can modify budget directly
- No multi-step approval processes

### Extension Solution

**Two Approval Modes:**

1. **Simple Approval (Single Approver)**
   - Configure "Require Approval" on template
   - Designate specific "Default Approver User ID"
   - Only designated approver can approve lines
   - Batch can override with different approver

2. **BC Workflow Integration (Multi-Step)**
   - Configure "Approval Workflow Code" on template
   - Workflow events registered with BC Workflow Management
   - Configure custom workflow templates for budget journals
   - Support for multiple approval levels
   - Integration with BC's Approval Entry system

**Workflow Events:**
| Event | Description |
|-------|-------------|
| SendBudgetTransferJnlForApproval | Transfer journal line sent for approval |
| CancelBudgetTransferJnlApprovalReq | Transfer approval request cancelled |
| SendBudgetRevisionJnlForApproval | Revision journal line sent for approval |
| CancelBudgetRevisionJnlApprovalReq | Revision approval request cancelled |

**Workflow Responses:**
| Response | Description |
|----------|-------------|
| SetTransferJnlStatusToPendingApproval | Sets transfer line status to Pending |
| ReopenBudgetTransferJnlLine | Reopens transfer line to Open status |
| SetRevisionJnlStatusToPendingApproval | Sets revision line status to Pending |
| ReopenBudgetRevisionJnlLine | Reopens revision line to Open status |

**Status Workflow:**
```
+---------+     Send for      +-----------------+     Approve     +----------+
|  Open   | ---------------->  | Pending Approval | -------------->  | Approved |
+---------+     Approval      +-----------------+                 +----------+
     ^                               |                                  |
     |                               | Reject                           |
     |         Reopen               v                                  | Register
     +------------------------  +----------+                           v
                               | Rejected |                       +----------+
                               +----------+                       |  Posted  |
                                                                  +----------+
```

**Register Button Behavior:**
- Register action is only enabled when line Status = Approved
- Only approved lines can be registered to the G/L Budget
- Creates G/L Budget Entries with appropriate reason code

---

## 9. Standard G/L Budget Restrictions

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Edit Budget Button | Always available | Hidden when control enabled | Prevents direct edits |
| Import from Excel | Always available | Hidden when control enabled | Forces use of journals |
| Export to Excel | Always available | Hidden when control enabled | Maintains audit integrity |
| User Notification | No | Yes | Informs users of restrictions |
| Quick Access to Journals | No | Yes | Navigate to Transfer/Revision journals |

### Extension Solution
When Budget Control is enabled:
- EditBudget action is hidden
- ImportBudgetFromExcel action is hidden
- ExportBudgetToExcel action is hidden
- Notification displayed explaining restrictions
- Actions added to open Transfer/Revision journals

---

## 10. Master Data Enhancements

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Exclude G/L Account | No | Yes | Skip validation for specific accounts |
| Item Category Expense Type | No | Yes | Redirect to inventory adjustment account |
| Account Override | No | Yes | Specify budget account for item category |

### Standard BC Limitations
- All accounts validated the same way
- No way to exclude accounts like Salaries from control
- Budget always uses purchase account from posting setup

### Extension Solution
**G/L Account Card:**
- "Disable Budget Check" toggle
- Audit fields: Disabled By, Disabled Date

**Item Category Card:**
- "Expense Category" toggle
- "Budget G/L Account Override" field
- Redirects validation from purchase account to inventory adjustment

---

## 11. Reporting & Analytics

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| Budget vs Actual Report | Yes | Enhanced | - |
| Budget Statistics Dashboard | No | Yes | Comprehensive budget overview |
| Utilization Percentage | No | Yes | Visual budget consumption |
| Drilldown to Entries | Limited | Full drilldown | Access all related entries |
| Export to Excel | Yes | Yes | - |
| Validation Log Report | No | Yes | Audit trail of validations |
| Commitment Report | No | Yes | View all commitments |

### Standard BC Limitations
- Basic budget vs actual comparison only
- No commitment visibility in reports
- No utilization metrics

### Extension Solution
**Budget Statistics Dashboard:**
- Filter by Budget Name, Date, Dimensions, Accounts
- Show Metrics filter: Monthly/Quarterly/Yearly
- Summary totals with utilization percentage
- Drilldown to G/L Budget Entries
- Drilldown to Commitment Entries
- Color-coded availability status

**Budget Statistics FactBox:**
- Allocated, Encumbrance, Pre-Encumbrance, Consumed, Available
- Drilldown capabilities to source entries
- Utilization percentage with color styling
- Validation result display

---

## 12. General Ledger Journal Integration

| Feature | Standard BC G/L Budget | NGT Budget Control Extension | Gap Addressed |
|---------|------------------------|------------------------------|---------------|
| G/L Journal Validation | No | Yes | Validate journal entries |
| Journal Budget Check | No | Yes | Check before posting |
| Event Integration | No | Yes | Automatic validation on post |

### Standard BC Limitations
- G/L Journal entries not validated against budget
- Can post expenses exceeding budget

### Extension Solution
- Event subscriber on G/L Journal posting
- Validates debit entries against budget
- Configurable via setup (Control G/L Journal)

---

## 13. Summary Comparison Matrix

| Category | Standard BC | NGT Extension | Improvement |
|----------|-------------|---------------|-------------|
| **Setup & Config** | Basic | Comprehensive | +80% |
| **Commitment Tracking** | None | Full | +100% |
| **Validation** | None | Real-time | +100% |
| **Period Management** | Manual | Automatic | +90% |
| **Document Integration** | None | Full | +100% |
| **Budget Journals** | None | Template-based Transfer & Revision | +100% |
| **Approval Workflows** | None | Simple + BC Workflow | +100% |
| **Standard Restrictions** | None | Edit/Import disabled | +100% |
| **Master Data** | None | G/L & Item Category | +100% |
| **Reporting** | Basic | Dashboard & Logs | +70% |
| **Audit Trail** | None | Complete | +100% |

---

## 14. Business Value

### Problems Solved by the Extension

1. **Budget Overruns**
   - Standard BC: Users can post transactions regardless of budget
   - Extension: Automatic blocking or warning when budget exceeded

2. **Lack of Visibility**
   - Standard BC: Must run reports to see budget status
   - Extension: Real-time FactBox on every purchase document

3. **No Commitment Tracking**
   - Standard BC: Open POs not reflected in budget
   - Extension: Encumbrance tracking reserves funds immediately

4. **Uncontrolled Changes**
   - Standard BC: Anyone can edit budget directly
   - Extension: Template-based journals with approval and audit trail

5. **Manual Period Handling**
   - Standard BC: Users must manage period boundaries
   - Extension: Automatic Monthly/Quarterly/Yearly calculations

6. **No Carry Forward**
   - Standard BC: Unused budget lost at period end
   - Extension: Optional automatic carry forward

---

## 15. Technical Architecture

```
+---------------------------------------------------------------------+
|                     STANDARD BUSINESS CENTRAL                        |
+---------------------------------------------------------------------+
|  G/L Budget Name (Table 95)                                         |
|  G/L Budget Entry (Table 96)                                        |
|  General Posting Setup (Table 252)                                  |
|  Purchase Header/Line (Tables 38/39)                                |
|  G/L Entry (Table 17)                                               |
+---------------------------------------------------------------------+
                                |
                                | Reads/Extends
                                v
+---------------------------------------------------------------------+
|                    NGT BUDGET CONTROL EXTENSION                      |
+---------------------------------------------------------------------+
|  TABLES                                                              |
|  +-- NGT_BudgetControlSetup (50100)                                 |
|  +-- NGT_BudgetSnapshot (50102) - Temporary                         |
|  +-- NGT_BudgetCommitmentEntry (50103)                              |
|  +-- NGT_BudgetJournalBatchRule (50104) - Legacy                    |
|  +-- NGT_BudgetTransferJnlLine (50105)                              |
|  +-- NGT_BudgetRevisionJnlLine (50106)                              |
|  +-- NGT_BudgetValidationLog (50107)                                |
|  +-- NGT_PurchaseRequisition (50108)                                |
|  +-- NGT_PurchRequisitionLine (50109)                               |
|  +-- NGT_BudgetJournalTemplate (50110) - NEW                        |
|  +-- NGT_BudgetJournalBatch (50111) - NEW                           |
+---------------------------------------------------------------------+
|  ENUMS                                                               |
|  +-- NGT_BudgetInterval (50100) - Monthly/Quarterly/Yearly          |
|  +-- NGT_BudgetExceedAction (50101) - Error/Warning                 |
|  +-- NGT_BudgetCheckStatus (50102) - Pending/Passed/Warning/Failed  |
|  +-- NGT_BudgetEntryType (50103) - PreEnc/Enc/Consumption/Adj       |
|  +-- NGT_BudgetValidationResult (50104) - Passed/Failed/Warning     |
|  +-- NGT_BudgetReasonCode (50105) - Original/Transfer/Revision      |
|  +-- NGT_BudgetJournalType (50106) - Transfer/Revision              |
|  +-- NGT_TransferRestriction (50107) - None/DiffGL/SameGLDiffDim    |
+---------------------------------------------------------------------+
|  TABLE EXTENSIONS                                                    |
|  +-- NGT_PurchaseLineExt (50100) - Budget fields on Purchase Line   |
|  +-- NGT_GLBudgetEntryExt (50101) - Reason Code on Budget Entry     |
|  +-- NGT_GLAccountExt (50102) - Disable Budget Check                |
|  +-- NGT_ItemCategoryExt (50103) - Expense Category                 |
+---------------------------------------------------------------------+
|  CODEUNITS                                                           |
|  +-- NGT_BudgetPeriodUtility (50110) - Period calculations          |
|  +-- NGT_BudgetDimensionUtility (50111) - Dimension handling        |
|  +-- NGT_BudgetAccountMapper (50112) - G/L Account resolution       |
|  +-- NGT_BudgetSnapshotHelper (50113) - Budget data retrieval       |
|  +-- NGT_BudgetControlUtility (50114) - Validation logic            |
|  +-- NGT_BudgetTransferPostUtil (50115) - Transfer registration     |
|  +-- NGT_BudgetRevisionPostUtil (50116) - Revision registration     |
|  +-- NGT_BudgetPurchEventMgmt (50120) - Purchase events             |
|  +-- NGT_BudgetGenJnlEventMgmt (50121) - Journal events             |
|  +-- NGT_BudgetJnlApprovalMgmt (50125) - Approval management        |
|  +-- NGT_BudgetJnlWFEventHandler (50126) - Workflow events          |
+---------------------------------------------------------------------+
|  PAGES                                                               |
|  +-- NGT_BudgetTransferJournal (50100)                              |
|  +-- NGT_BudgetRevisionJournal (50101)                              |
|  +-- NGT_BudgetJnlBatchRules (50102) - Legacy                       |
|  +-- NGT_BudgetCommitmentEntries (50103)                            |
|  +-- NGT_BudgetStatisticsFactBox (50104)                            |
|  +-- NGT_BudgetStatisticsDashboard (50105)                          |
|  +-- NGT_BudgetValidationLog (50106)                                |
|  +-- NGT_BudgetControlSetup (50107)                                 |
|  +-- NGT_PurchBudgetFactBox (50109)                                 |
|  +-- NGT_PurchaseRequisition (50110)                                |
|  +-- NGT_PurchRequisitionSubform (50111)                            |
|  +-- NGT_PurchaseRequisitions (50112)                               |
|  +-- NGT_BudgetJnlTemplates (50116) - NEW                           |
|  +-- NGT_BudgetJnlTemplateCard (50117) - NEW                        |
|  +-- NGT_BudgetJnlBatches (50118) - NEW                             |
+---------------------------------------------------------------------+
|  PAGE EXTENSIONS                                                     |
|  +-- Purchase Order/Subform (50100-50101)                           |
|  +-- Purchase Invoice/Subform (50102-50103)                         |
|  +-- Purchase Credit Memo/Subform (50104-50105)                     |
|  +-- Purchase Return Order/Subform (50106-50107)                    |
|  +-- G/L Budget Names (50108)                                       |
|  +-- G/L Budget Entries (50109)                                     |
|  +-- G/L Account Card (50110)                                       |
|  +-- Chart of Accounts (50111)                                      |
|  +-- Item Category Card (50112)                                     |
|  +-- Item Categories (50113)                                        |
|  +-- Purchase Quote/Subform (50114-50115)                           |
+---------------------------------------------------------------------+
```

---

## 16. Conclusion

The NGT Budget Control Extension transforms Business Central's informational G/L Budget into a comprehensive budget enforcement system. By addressing the critical gaps in commitment tracking, real-time validation, and controlled budget management, organizations can:

- **Prevent budget overruns** before they occur
- **Track commitments** from requisition through payment
- **Maintain audit trails** of all budget activities
- **Automate period management** with carry forward
- **Empower users** with real-time budget visibility
- **Control budget changes** through template-based journals with approval workflows

The extension is designed to work seamlessly with BC's existing G/L Budget, enhancing rather than replacing the standard functionality.

---

*Document Version: 2.0*
*Last Updated: January 2026*
*Extension Version: BC 27 (SaaS Compatible)*
