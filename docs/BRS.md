# Business Requirements Specification (BRS)

## NGT Budget Control Extension for Microsoft Dynamics 365 Business Central

---

## Document Control

| Item | Details |
|------|---------|
| **Document Title** | NGT Budget Control Extension - BRS |
| **Version** | 2.0 |
| **Status** | Draft |
| **Created Date** | January 2025 |
| **Last Updated** | January 2026 |
| **Author** | Kanel SOENG |
| **Reviewed By** | [Reviewer Name] |
| **Approved By** | [Approver Name] |

### Revision History

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 1.0 | Jan 2025 | Kanel SOENG | Initial draft |
| 2.0 | Jan 2026 | Kanel SOENG | Updated with Gap Analysis findings |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Business Objectives](#2-business-objectives)
3. [Project Scope](#3-project-scope)
4. [Stakeholders](#4-stakeholders)
5. [Functional Requirements](#5-functional-requirements)
6. [Non-Functional Requirements](#6-non-functional-requirements)
7. [Business Rules](#7-business-rules)
8. [Data Requirements](#8-data-requirements)
9. [Integration Requirements](#9-integration-requirements)
10. [Security Requirements](#10-security-requirements)
11. [Assumptions and Constraints](#11-assumptions-and-constraints)
12. [Glossary](#12-glossary)
13. [Appendix](#13-appendix)

---

## 1. Executive Summary

### 1.1 Purpose

This Business Requirements Specification (BRS) document defines the functional and non-functional requirements for the NGT Budget Control Extension for Microsoft Dynamics 365 Business Central. The extension enhances native financial management capabilities by providing centralized, real-time budget enforcement integrated with standard G/L Budgets.

### 1.2 Background

Organizations using Business Central require robust budget control mechanisms to prevent overspending and maintain financial discipline. The standard G/L Budget functionality lacks automated enforcement capabilities, creating a need for an extension that provides real-time validation across purchase documents and journals.

### 1.3 Solution Overview

The NGT Budget Control Extension transforms Business Central's informational G/L Budget into a comprehensive budget enforcement system by addressing critical gaps in:
- **Commitment Tracking** - Pre-encumbrance, encumbrance, and consumption tracking
- **Real-Time Validation** - Automatic budget checks at document release and approval
- **Controlled Budget Management** - Template-based journals with approval workflows
- **Period Management** - Automatic carry forward of unused budget

### 1.4 Gap Analysis Summary

| Category | Standard BC | NGT Extension | Improvement |
|----------|-------------|---------------|-------------|
| Setup & Config | Basic | Comprehensive | +80% |
| Commitment Tracking | None | Full | +100% |
| Validation | None | Real-time | +100% |
| Period Management | Manual | Automatic | +90% |
| Document Integration | None | Full | +100% |
| Budget Journals | None | Template-based | +100% |
| Approval Workflows | None | Simple + BC Workflow | +100% |
| Standard Restrictions | None | Edit/Import disabled | +100% |
| Master Data | None | G/L & Item Category | +100% |
| Reporting | Basic | Dashboard & Logs | +70% |
| Audit Trail | None | Complete | +100% |

---

## 2. Business Objectives

| ID | Objective | Success Criteria |
|----|-----------|------------------|
| BO-001 | Prevent budget overruns | Zero unauthorized budget exceedances |
| BO-002 | Provide real-time budget visibility | Budget status available on all purchase documents |
| BO-003 | Enable flexible budget management | Support for transfers and revisions with audit trail |
| BO-004 | Maintain compliance and governance | All budget changes require approval workflows |
| BO-005 | Support multi-dimensional budgeting | Up to six dimensions supported per budget line |
| BO-006 | Track budget commitments | Full visibility from requisition through payment |
| BO-007 | Automate period management | Automatic carry forward of unused budget |

### 2.1 Problems Solved

| Problem | Standard BC Limitation | Extension Solution |
|---------|------------------------|-------------------|
| Budget Overruns | Users can post regardless of budget | Automatic blocking or warning when exceeded |
| Lack of Visibility | Must run reports to see status | Real-time FactBox on every purchase document |
| No Commitment Tracking | Open POs not reflected in budget | Encumbrance tracking reserves funds immediately |
| Uncontrolled Changes | Anyone can edit budget directly | Template-based journals with approval |
| Manual Period Handling | Users must manage period boundaries | Automatic Monthly/Quarterly/Yearly calculations |
| No Carry Forward | Unused budget lost at period end | Optional automatic carry forward |

---

## 3. Project Scope

### 3.1 In Scope

- Budget activation and configuration
- Purchase document validation (Requisitions, Quotations, Orders, Invoices, Credit Memos, Return Orders)
- G/L Journal entry validation
- Budget transfer and revision journals with template hierarchy
- Multi-dimensional budget control (up to 6 dimensions)
- Commitment accounting (Pre-encumbrance, Encumbrance, Consumption)
- Real-time budget statistics FactBox
- Approval workflow integration (Simple + BC Workflow)
- Security and governance controls
- Standard G/L Budget feature restrictions

### 3.2 Out of Scope

- Sales document budget control
- Fixed asset budget control
- Multi-company budget consolidation
- External system integrations (outside BC)
- Mobile application development

---

## 4. Stakeholders

| Role | Responsibility | Department |
|------|---------------|------------|
| Finance Manager | Budget approval, configuration oversight | Finance |
| Budget Controller | Daily budget monitoring, transfers | Finance |
| Procurement Manager | Purchase document processing | Procurement |
| Accounts Payable | Invoice processing | Finance |
| System Administrator | Technical configuration, security | IT |
| End Users | Document creation, submission | Various |

---

## 5. Functional Requirements

### 5.1 System Configuration Module

#### FR-5.1.1 Budget Activation

| Requirement ID | FR-5.1.1 |
|----------------|----------|
| **Title** | Budget Activation and Selection |
| **Description** | The system shall allow users to select an existing standard G/L Budget and define an Activation Date to determine when budget enforcement begins. |
| **Priority** | High |
| **Acceptance Criteria** | <ul><li>User can select from available G/L Budgets</li><li>Activation date is configurable</li><li>Only one budget can be active at a time</li><li>Enable/Disable toggle for budget control</li></ul> |

#### FR-5.1.2 Validation Interval Configuration

| Requirement ID | FR-5.1.2 |
|----------------|----------|
| **Title** | Budget Validation Intervals |
| **Description** | The system shall support budget checking by configurable periods with automatic period boundary detection. |
| **Priority** | High |
| **Supported Intervals** | <ul><li>Monthly</li><li>Quarterly</li><li>Yearly</li></ul> |
| **Acceptance Criteria** | Administrator can configure validation interval from setup page |

#### FR-5.1.3 Carry Forward Functionality

| Requirement ID | FR-5.1.3 |
|----------------|----------|
| **Title** | Budget Carry Forward |
| **Description** | In monthly or quarterly modes, the system shall automatically roll over unutilized budget figures from previous periods to the current period. |
| **Priority** | Medium |
| **Acceptance Criteria** | <ul><li>Unutilized amounts automatically added to next period</li><li>Carry forward calculation is auditable</li><li>Option to enable/disable carry forward</li><li>Report setting for carry forward visibility</li></ul> |

#### FR-5.1.4 Validation Mode Configuration

| Requirement ID | FR-5.1.4 |
|----------------|----------|
| **Title** | Validation Mode Toggle (Failure Behavior) |
| **Description** | Administrators shall be able to toggle between validation modes to determine system behavior when budget is exceeded. |
| **Priority** | High |

| Mode | Behavior |
|------|----------|
| Hard Stop (Error) | Blocks the transaction entirely if budget is exceeded |
| Warning | Displays notification but allows user to proceed |

#### FR-5.1.5 Document Type Control Settings

| Requirement ID | FR-5.1.5 |
|----------------|----------|
| **Title** | Document Type Validation Toggles |
| **Description** | The system shall provide granular control over which document types are subject to budget validation. |
| **Priority** | High |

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

### 5.2 Dimension Management Module

#### FR-5.2.1 Multi-Dimension Support

| Requirement ID | FR-5.2.1 |
|----------------|----------|
| **Title** | Six-Dimension Budget Control |
| **Description** | The system shall maintain budget control for up to six different dimension combinations (compared to standard BC's 4 budget dimensions). |
| **Priority** | High |
| **Acceptance Criteria** | <ul><li>Support for Global Dimension 1 and 2</li><li>Support for Shortcut Dimensions 3-6</li><li>Each dimension independently configurable</li></ul> |

#### FR-5.2.2 Granular Dimension Validation

| Requirement ID | FR-5.2.2 |
|----------------|----------|
| **Title** | Line-Level Dimension Validation |
| **Description** | Users can select any two dimensions on a purchase document line to be validated against the budget assigned to those specific dimension codes. |
| **Priority** | High |
| **Acceptance Criteria** | Budget validation considers dimension combination on each line |

---

### 5.3 Commitment Accounting Module

#### FR-5.3.1 Commitment Entry Types

| Requirement ID | FR-5.3.1 |
|----------------|----------|
| **Title** | Budget Commitment Tracking |
| **Description** | The system shall track budget commitments through three stages: Pre-Encumbrance, Encumbrance, and Consumption. |
| **Priority** | High |

| Type | Source | Description |
|------|--------|-------------|
| Pre-Encumbrance | Purchase Requisitions | Early-stage fund reservation |
| Encumbrance | Released Purchase Orders | Committed funds not yet invoiced |
| Consumption | Posted Invoices/Journals | Actual expenses recorded |

#### FR-5.3.2 Available Budget Calculation

| Requirement ID | FR-5.3.2 |
|----------------|----------|
| **Title** | Real-Time Available Balance |
| **Description** | The system shall calculate available budget in real-time using the following formula: |
| **Priority** | High |

```
Available Budget = Allocated Amount
                 + Carry Forward Amount
                 - Pre-Encumbrance Amount
                 - Encumbrance Amount
                 - Consumed Amount
```

#### FR-5.3.3 Commitment Lifecycle Flow

| Requirement ID | FR-5.3.3 |
|----------------|----------|
| **Title** | Commitment Stage Transitions |
| **Description** | The system shall automatically manage commitment transitions through document lifecycle. |
| **Priority** | High |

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

---

### 5.4 Purchase Document Integration Module

#### FR-5.4.1 Supported Document Types

| Requirement ID | FR-5.4.1 |
|----------------|----------|
| **Title** | Purchase Document Validation |
| **Description** | Budget validation shall be automated for the following document types with corresponding commitment types: |
| **Priority** | High |

| Document Type | Validation Required | Commitment Type |
|---------------|---------------------|-----------------|
| Purchase Requisition | Yes (Custom) | Pre-Encumbrance |
| Purchase Quote | Configurable | Informational |
| Purchase Order | Yes (Always) | Encumbrance |
| Blanket Purchase Order | Yes (Always) | Encumbrance |
| Purchase Invoice | Configurable | Consumption |
| Purchase Credit Memo | Configurable | Consumption (reversal) |
| Purchase Return Order | Configurable | Consumption (reversal) |
| G/L Journal | Configurable | Consumption |

#### FR-5.4.2 Validation Trigger Points

| Requirement ID | FR-5.4.2 |
|----------------|----------|
| **Title** | Budget Check Trigger Points |
| **Description** | Budget checks shall occur at specific document lifecycle events. |
| **Priority** | High |
| **Trigger Events** | <ul><li>Document Release</li><li>Send for Approval</li><li>Before Posting</li></ul> |

#### FR-5.4.3 Line-Level Enforcement

| Requirement ID | FR-5.4.3 |
|----------------|----------|
| **Title** | Multi-Line Document Validation |
| **Description** | If a document contains multiple lines, the system shall validate each line individually; the entire document is blocked if any single line fails budget validation. |
| **Priority** | High |
| **Acceptance Criteria** | <ul><li>All lines validated before document proceeds</li><li>Clear error message identifying failing line(s)</li><li>Failed line details include G/L Account and Dimensions</li><li>Visual status indicator per line</li></ul> |

#### FR-5.4.4 Validation Status Indicators

| Requirement ID | FR-5.4.4 |
|----------------|----------|
| **Title** | Line-Level Budget Status Display |
| **Description** | Each document line shall display a visual indicator of budget validation status. |
| **Priority** | Medium |

| Status | Description | Color |
|--------|-------------|-------|
| Passed | Sufficient budget available | Green |
| Warning | Budget exceeded but allowed | Yellow |
| Failed | Budget exceeded and blocked | Red |
| Skipped | Validation not applicable | Gray |
| Pending | Not yet validated | Standard |

#### FR-5.4.5 Budget Date Override

| Requirement ID | FR-5.4.5 |
|----------------|----------|
| **Title** | Custom Budget Date |
| **Description** | Users shall have the ability to change a custom "Budget Date" on document lines to validate against past or future budget periods. |
| **Priority** | Medium |
| **Acceptance Criteria** | <ul><li>Budget Date field available on document lines</li><li>Defaults to Posting Date if not specified</li><li>Validation uses Budget Date for period determination</li></ul> |

---

### 5.5 Budget Journals Module

#### FR-5.5.1 Budget Journal Template Hierarchy

| Requirement ID | FR-5.5.1 |
|----------------|----------|
| **Title** | Template-Based Journal Structure |
| **Description** | The system shall implement a hierarchical journal structure for budget management. |
| **Priority** | High |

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

#### FR-5.5.2 Budget Transfer Journal

| Requirement ID | FR-5.5.2 |
|----------------|----------|
| **Title** | G/L Budget Transfer Journal |
| **Description** | A custom journal to handle mid-year reallocations between dimensions or G/L accounts. |
| **Priority** | High |
| **Features** | <ul><li>Transfer between same G/L, different dimensions</li><li>Transfer between different G/L accounts</li><li>Balanced entries (debit = credit)</li></ul> |

#### FR-5.5.3 Budget Revision Journal

| Requirement ID | FR-5.5.3 |
|----------------|----------|
| **Title** | Budget Revision Journal |
| **Description** | Journal for adding or deducting total budget amounts outside of transfers. |
| **Priority** | High |
| **Features** | <ul><li>Increase budget allocation</li><li>Decrease budget allocation</li><li>Mandatory reason codes</li><li>Option to allow/disallow negative revisions</li></ul> |

#### FR-5.5.4 Journal Template Types

| Requirement ID | FR-5.5.4 |
|----------------|----------|
| **Title** | Budget Journal Template Configuration |
| **Description** | The system shall support distinct templates with configurable settings. |
| **Priority** | High |

| Type | Purpose | Key Settings |
|------|---------|--------------|
| Transfer | Move funds between accounts/dimensions | Transfer Restriction, Max Amounts |
| Revision | Increase or decrease budget amounts | Allow Negative Revision |

**Transfer Restriction Options:**

| Restriction | Description |
|-------------|-------------|
| None | Any transfer allowed |
| Different G/L Accounts Only | Must transfer between different G/L accounts |
| Same G/L - Different Dimensions | Must keep same G/L but change dimensions |

#### FR-5.5.5 Template Settings

| Requirement ID | FR-5.5.5 |
|----------------|----------|
| **Title** | Journal Template Configuration Options |
| **Description** | Each template shall support the following configurable settings: |
| **Priority** | High |

| Setting | Description |
|---------|-------------|
| Transfer Restriction | Controls what transfers are allowed |
| Allow Negative Revision | Permits budget decreases |
| Reason Code Mandatory | Requires reason code on all lines |
| Default Reason Code | Pre-populates reason code |
| Require Approval | Enables approval workflow |
| Default Approver User ID | Designated approver |
| Approval Workflow Code | BC Workflow template reference |
| Max Line Amount | Maximum amount per journal line |
| Max Batch Amount | Maximum total for batch |

#### FR-5.5.6 Batch Override Capabilities

| Requirement ID | FR-5.5.6 |
|----------------|----------|
| **Title** | Batch-Level Setting Overrides |
| **Description** | Authorized users shall be able to override template settings at the batch level. |
| **Priority** | Medium |

| Override Option | Description |
|-----------------|-------------|
| Ignore Template Restriction | Bypass transfer restrictions |
| Override Require Approval | Bypass approval requirement |
| Override Approver User ID | Use different approver |
| Override Max Line Amount | Allow higher line amounts |
| Override Max Batch Amount | Allow higher batch totals |
| Restrict to Allowed Users | Limit batch access |

#### FR-5.5.7 Negative Balance Prevention

| Requirement ID | FR-5.5.7 |
|----------------|----------|
| **Title** | Source Account Protection |
| **Description** | The system shall block transfers that would result in a negative balance in the source account. |
| **Priority** | High |
| **Acceptance Criteria** | <ul><li>Pre-validation before posting</li><li>Clear error message on insufficient balance</li><li>Display available balance for source</li></ul> |

#### FR-5.5.8 Reason Code Tracking

| Requirement ID | FR-5.5.8 |
|----------------|----------|
| **Title** | Budget Entry Reason Codes |
| **Description** | All budget changes shall be tagged with reason codes for audit purposes. |
| **Priority** | High |

| Code | Description |
|------|-------------|
| Original | Initial budget load |
| Transfer | Moved from another account |
| Revision | Budget adjustment |

---

### 5.6 Approval Workflow Module

#### FR-5.6.1 Approval Modes

| Requirement ID | FR-5.6.1 |
|----------------|----------|
| **Title** | Dual Approval Mode Support |
| **Description** | The system shall support two approval mechanisms for budget journals. |
| **Priority** | High |

**Mode 1: Simple Approval (Single Approver)**
- Configure "Require Approval" on template
- Designate specific "Default Approver User ID"
- Only designated approver can approve lines
- Batch can override with different approver

**Mode 2: BC Workflow Integration (Multi-Step)**
- Configure "Approval Workflow Code" on template
- Workflow events registered with BC Workflow Management
- Configure custom workflow templates for budget journals
- Support for multiple approval levels
- Integration with BC's Approval Entry system

#### FR-5.6.2 Workflow Events

| Requirement ID | FR-5.6.2 |
|----------------|----------|
| **Title** | Budget Journal Workflow Events |
| **Description** | The system shall register the following events with BC Workflow Management: |
| **Priority** | High |

| Event | Description |
|-------|-------------|
| SendBudgetTransferJnlForApproval | Transfer journal line sent for approval |
| CancelBudgetTransferJnlApprovalReq | Transfer approval request cancelled |
| SendBudgetRevisionJnlForApproval | Revision journal line sent for approval |
| CancelBudgetRevisionJnlApprovalReq | Revision approval request cancelled |

#### FR-5.6.3 Workflow Responses

| Requirement ID | FR-5.6.3 |
|----------------|----------|
| **Title** | Budget Journal Workflow Responses |
| **Description** | The system shall provide the following workflow response handlers: |
| **Priority** | High |

| Response | Description |
|----------|-------------|
| SetTransferJnlStatusToPendingApproval | Sets transfer line status to Pending |
| ReopenBudgetTransferJnlLine | Reopens transfer line to Open status |
| SetRevisionJnlStatusToPendingApproval | Sets revision line status to Pending |
| ReopenBudgetRevisionJnlLine | Reopens revision line to Open status |

#### FR-5.6.4 Approval Status Workflow

| Requirement ID | FR-5.6.4 |
|----------------|----------|
| **Title** | Journal Line Status Transitions |
| **Description** | Journal lines shall follow a defined status workflow: |
| **Priority** | High |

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

### 5.7 Master Data Customizations Module

#### FR-5.7.1 G/L Account Budget Exclusion

| Requirement ID | FR-5.7.1 |
|----------------|----------|
| **Title** | Disable Budget Check Toggle |
| **Description** | The G/L Account Card shall include a toggle to disable budget checking for specific accounts (e.g., Salaries) that should always process regardless of budget. |
| **Priority** | Medium |
| **Acceptance Criteria** | <ul><li>Boolean field "Disable Budget Check" on G/L Account Card</li><li>Excluded accounts bypass validation</li><li>Audit fields: Disabled By, Disabled Date</li></ul> |

#### FR-5.7.2 Item Category Expense Mapping

| Requirement ID | FR-5.7.2 |
|----------------|----------|
| **Title** | Expense Category Toggle |
| **Description** | Item Categories shall include an Expense Category toggle to redirect budget checks from the standard Purchase Account to the Inventory Adjustment Account for items that are expensed rather than inventoried. |
| **Priority** | Medium |
| **Acceptance Criteria** | <ul><li>"Expense Category" toggle field on Item Category</li><li>"Budget G/L Account Override" field</li><li>Budget validation uses correct account based on toggle</li></ul> |

---

### 5.8 Real-Time Analytics Module

#### FR-5.8.1 Budget Statistics FactBox

| Requirement ID | FR-5.8.1 |
|----------------|----------|
| **Title** | Budget Statistics FactBox |
| **Description** | A real-time drill-down view on purchase documents displaying comprehensive budget status. |
| **Priority** | High |

**FactBox Displays:**
| Field | Description |
|-------|-------------|
| Mapped G/L Account | Derived from posting setup |
| Budget Check Period | Current validation period |
| Allocated Amount | Total budget for period |
| Pre-Encumbrance Amount | Reserved from requisitions |
| Encumbrance Amount | Reserved from open POs |
| Amount Used (Invoice) | Invoiced amounts |
| Consumed Amount | Posted expenses |
| Budget Available Amount | Net remaining balance |
| Current Line Amount | Amount on selected line |
| Remaining After This Line | Projected balance after line |
| Utilization Percentage | Visual consumption indicator |
| Validation Result | Pass/Warning/Fail status |

**Supported Documents:**
- Purchase Order
- Purchase Invoice
- Purchase Credit Memo
- Purchase Return Order

#### FR-5.8.2 Budget Statistics Dashboard

| Requirement ID | FR-5.8.2 |
|----------------|----------|
| **Title** | Budget Analysis Dashboard |
| **Description** | A centralized page to view budget metrics with comprehensive filtering and drill-down capabilities. |
| **Priority** | Medium |
| **Features** | <ul><li>Filter by Budget Name, Date, Dimensions, Accounts</li><li>Show Metrics filter: Monthly/Quarterly/Yearly</li><li>Summary totals with utilization percentage</li><li>Drilldown to G/L Budget Entries</li><li>Drilldown to Commitment Entries</li><li>Color-coded availability status</li><li>Export to Excel capability</li></ul> |

#### FR-5.8.3 Validation Log

| Requirement ID | FR-5.8.3 |
|----------------|----------|
| **Title** | Budget Validation Audit Log |
| **Description** | The system shall maintain a complete log of all budget validations for audit purposes. |
| **Priority** | High |
| **Logged Information** | <ul><li>Validation timestamp</li><li>User ID</li><li>Document type and number</li><li>G/L Account and Dimensions</li><li>Validation result</li><li>Budget amounts at validation time</li></ul> |

---

### 5.9 Standard G/L Budget Restrictions Module

#### FR-5.9.1 Feature Disabling

| Requirement ID | FR-5.9.1 |
|----------------|----------|
| **Title** | Standard G/L Budget Feature Restrictions |
| **Description** | When Budget Control is enabled, the system shall restrict standard BC budget editing capabilities to maintain audit integrity. |
| **Priority** | High |

| Standard Feature | Action When Control Enabled |
|------------------|----------------------------|
| Edit Budget Button | Hidden |
| Import from Excel | Hidden |
| Export to Excel | Hidden |

#### FR-5.9.2 User Notification

| Requirement ID | FR-5.9.2 |
|----------------|----------|
| **Title** | Restriction Notification |
| **Description** | The system shall display a notification explaining why standard features are restricted and provide navigation to Transfer/Revision journals. |
| **Priority** | Medium |
| **Acceptance Criteria** | <ul><li>Notification displayed on G/L Budget page</li><li>Actions added to open Transfer Journal</li><li>Actions added to open Revision Journal</li></ul> |

---

### 5.10 Purchase Requisition Module

#### FR-5.10.1 Custom Requisition Document

| Requirement ID | FR-5.10.1 |
|----------------|----------|
| **Title** | Purchase Requisition Document |
| **Description** | The system shall provide a custom Purchase Requisition document type for early-stage fund reservation (pre-encumbrance). |
| **Priority** | Medium |
| **Features** | <ul><li>Header/Line structure similar to Purchase Order</li><li>Budget validation on approval</li><li>Pre-encumbrance entry creation</li><li>Conversion to Purchase Order</li><li>Pre-encumbrance reversal on conversion</li></ul> |

---

## 6. Non-Functional Requirements

### 6.1 Performance Requirements

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-001 | Budget validation response time | < 2 seconds per document |
| NFR-002 | FactBox refresh time | < 1 second |
| NFR-003 | Concurrent users supported | Minimum 50 users |
| NFR-004 | Budget calculation for 10,000 entries | < 5 seconds |

### 6.2 Usability Requirements

| ID | Requirement |
|----|-------------|
| NFR-005 | User interface consistent with BC standard design patterns |
| NFR-006 | All error messages shall be clear and actionable |
| NFR-007 | Help documentation accessible from all pages |
| NFR-008 | Support for multiple languages (localization ready) |

### 6.3 Reliability Requirements

| ID | Requirement |
|----|-------------|
| NFR-009 | System availability 99.5% during business hours |
| NFR-010 | No data loss during validation failures |
| NFR-011 | Graceful degradation if budget service unavailable |

### 6.4 Compatibility Requirements

| ID | Requirement |
|----|-------------|
| NFR-012 | Compatible with Business Central versions 21.0 and above |
| NFR-013 | Support for BC Online (SaaS) deployment |
| NFR-014 | Support for BC On-Premises deployment |
| NFR-015 | Extension Version: BC 27 (SaaS Compatible) |

---

## 7. Business Rules

### 7.1 Budget Validation Rules

| Rule ID | Rule Description |
|---------|------------------|
| BR-001 | Budget validation only applies to activated budgets |
| BR-002 | Documents with Budget Date outside active budget period are rejected |
| BR-003 | Credit Memos increase available budget (reverse consumption) |
| BR-004 | Return Orders increase available budget when posted |
| BR-005 | G/L Accounts marked as "Disable Budget Check" bypass all validation |
| BR-006 | Purchase Orders and Blanket Orders are always controlled when budget control is enabled |

### 7.2 Commitment Rules

| Rule ID | Rule Description |
|---------|------------------|
| BR-007 | Pre-encumbrance is created when Purchase Requisition is approved |
| BR-008 | Pre-encumbrance is reversed when Requisition is converted to PO |
| BR-009 | Encumbrance is created when Purchase Order is released |
| BR-010 | Encumbrance is reversed when Purchase Invoice is posted |
| BR-011 | Consumption entry is created when Invoice or Journal is posted |

### 7.3 Transfer Rules

| Rule ID | Rule Description |
|---------|------------------|
| BR-012 | Transfers must balance (total debits = total credits) |
| BR-013 | Source account cannot have negative balance after transfer |
| BR-014 | All transfers require approval before registration |
| BR-015 | Transfers within same G/L require different dimension values (when restricted) |
| BR-016 | Template restrictions can be overridden at batch level by authorized users |

### 7.4 Approval Rules

| Rule ID | Rule Description |
|---------|------------------|
| BR-017 | Budget transfers require minimum one approval level |
| BR-018 | Budget revisions require Finance Manager approval |
| BR-019 | Rejected transfers return to Open status (not deleted) |
| BR-020 | Only lines with Status = Approved can be registered |
| BR-021 | Approval workflow code takes precedence over simple approval when configured |

---

## 8. Data Requirements

### 8.1 Data Entities

| Entity | Table ID | Description | Source |
|--------|----------|-------------|--------|
| G/L Budget | 95 | Standard BC budget data | Business Central |
| G/L Budget Entry | 96 | Budget line entries | Business Central |
| Budget Control Setup | 50100 | Extension configuration | New Table |
| Budget Snapshot | 50102 | Temporary budget calculations | New Table (Temp) |
| Budget Commitment Entry | 50103 | Commitment tracking | New Table |
| Budget Journal Template | 50110 | Journal template configuration | New Table |
| Budget Journal Batch | 50111 | Journal batch management | New Table |
| Budget Transfer Jnl Line | 50105 | Transfer journal lines | New Table |
| Budget Revision Jnl Line | 50106 | Revision journal lines | New Table |
| Budget Validation Log | 50107 | Validation audit trail | New Table |
| Purchase Requisition | 50108 | Requisition header | New Table |
| Purch Requisition Line | 50109 | Requisition lines | New Table |

### 8.2 Enumerations

| Enum | ID | Values |
|------|-----|--------|
| Budget Interval | 50100 | Monthly, Quarterly, Yearly |
| Budget Exceed Action | 50101 | Error, Warning |
| Budget Check Status | 50102 | Pending, Passed, Warning, Failed, Skipped |
| Budget Entry Type | 50103 | Pre-Encumbrance, Encumbrance, Consumption, Adjustment |
| Budget Validation Result | 50104 | Passed, Failed, Warning |
| Budget Reason Code | 50105 | Original, Transfer, Revision |
| Budget Journal Type | 50106 | Transfer, Revision |
| Transfer Restriction | 50107 | None, Different G/L Only, Same G/L Different Dim |

### 8.3 Table Extensions

| Extension | ID | Base Table | New Fields |
|-----------|-----|------------|------------|
| Purchase Line Ext | 50100 | Purchase Line | Budget Date, Budget Status, Budget Check fields |
| G/L Budget Entry Ext | 50101 | G/L Budget Entry | Reason Code |
| G/L Account Ext | 50102 | G/L Account | Disable Budget Check, Disabled By, Disabled Date |
| Item Category Ext | 50103 | Item Category | Expense Category, Budget G/L Account Override |

### 8.4 Data Retention

| Data Type | Retention Period |
|-----------|------------------|
| Budget Entries | 7 years minimum |
| Commitment Entries | 7 years minimum |
| Transfer History | 7 years minimum |
| Validation Logs | 7 years minimum |
| Audit Logs | 7 years minimum |

---

## 9. Integration Requirements

### 9.1 Business Central Integration Points

| Integration Point | Type | Description |
|-------------------|------|-------------|
| G/L Budget | Read | Source budget data |
| G/L Budget Entry | Read/Write | Budget entries (via journals) |
| G/L Entry | Read | Posted transactions for consumption |
| Purchase Documents | Subscribe | Validation triggers |
| Approval Workflows | Integrate | Approval process |
| Dimensions | Read | Dimension values |
| General Posting Setup | Read | G/L Account mapping |

### 9.2 Event Subscriptions

| Event | Codeunit | Action |
|-------|----------|--------|
| OnBeforeReleasePurchaseDoc | 50120 | Trigger budget validation |
| OnBeforeSendForApproval | 50120 | Trigger budget validation |
| OnAfterPostPurchaseDoc | 50120 | Update consumption, reverse encumbrance |
| OnBeforePostGenJnlLine | 50121 | Validate G/L Journal entries |
| OnAfterPostGenJnlLine | 50121 | Create consumption entry |

### 9.3 Codeunit Architecture

| Codeunit | ID | Purpose |
|----------|-----|---------|
| Budget Period Utility | 50110 | Period calculations |
| Budget Dimension Utility | 50111 | Dimension handling |
| Budget Account Mapper | 50112 | G/L Account resolution |
| Budget Snapshot Helper | 50113 | Budget data retrieval |
| Budget Control Utility | 50114 | Validation logic |
| Budget Transfer Post Util | 50115 | Transfer registration |
| Budget Revision Post Util | 50116 | Revision registration |
| Budget Purch Event Mgmt | 50120 | Purchase document events |
| Budget GenJnl Event Mgmt | 50121 | Journal events |
| Budget Jnl Approval Mgmt | 50125 | Approval management |
| Budget Jnl WF Event Handler | 50126 | Workflow events |

---

## 10. Security Requirements

### 10.1 Permission Sets

| Permission Set | Description | Access Level |
|----------------|-------------|--------------|
| NGT-BUDGET-ADMIN | Full system administration | Full |
| NGT-BUDGET-CONTROLLER | Budget monitoring and transfers | Modify |
| NGT-BUDGET-USER | View budget status | Read Only |

### 10.2 Feature Restrictions

| Requirement ID | Requirement |
|----------------|-------------|
| SR-001 | Disable standard "Edit" button in G/L Budget window when control enabled |
| SR-002 | Disable "Import from Excel" in G/L Budget window when control enabled |
| SR-003 | Disable "Export to Excel" in G/L Budget window when control enabled |
| SR-004 | All budget modifications must occur through extension journals |

### 10.3 Audit Requirements

| Requirement ID | Requirement |
|----------------|-------------|
| SR-005 | All budget changes must be logged with user, timestamp, and reason |
| SR-006 | Reason codes mandatory for all transfer and revision entries |
| SR-007 | Change log viewable by authorized users |
| SR-008 | G/L Account disable changes must record user and date |
| SR-009 | All validation results must be logged |

---

## 11. Assumptions and Constraints

### 11.1 Assumptions

| ID | Assumption |
|----|------------|
| A-001 | Standard G/L Budgets are already configured in Business Central |
| A-002 | Dimension values are properly maintained |
| A-003 | Users have appropriate BC licenses |
| A-004 | Approval workflows are configured in Business Central |
| A-005 | General Posting Setup is properly configured |

### 11.2 Constraints

| ID | Constraint |
|----|------------|
| C-001 | Extension must not modify base BC tables (table extensions only) |
| C-002 | Must comply with Microsoft AppSource requirements |
| C-003 | Performance must not degrade standard BC operations |
| C-004 | Must support cloud (SaaS) deployment model |
| C-005 | Standard G/L Budget features disabled when control enabled |

### 11.3 Dependencies

| ID | Dependency |
|----|------------|
| D-001 | Microsoft Dynamics 365 Business Central v21.0+ |
| D-002 | Standard G/L Budget functionality |
| D-003 | Business Central Approval Workflow module |
| D-004 | General Posting Setup configuration |

---

## 12. Glossary

| Term | Definition |
|------|------------|
| **Allocated Budget** | Total budget amount assigned for a period |
| **Pre-Encumbrance** | Funds reserved by purchase requisitions before formal PO |
| **Encumbrance** | Funds reserved by open, unposted purchase orders |
| **Consumed/Used** | Actual expenses posted to the general ledger |
| **Available Balance** | Remaining budget after all commitments and consumption |
| **Hard Stop** | Validation mode that blocks transactions exceeding budget |
| **Warning Mode** | Validation mode that allows transactions with notification |
| **Carry Forward** | Transfer of unutilized budget to subsequent periods |
| **Budget Transfer** | Reallocation of budget between accounts or dimensions |
| **Budget Revision** | Increase or decrease of total budget allocation |
| **Commitment Accounting** | Tracking of funds through pre-encumbrance, encumbrance, and consumption stages |
| **Budget Journal Template** | Configuration container for journal settings and restrictions |
| **Budget Journal Batch** | Grouping of journal lines with optional template overrides |

---

## 13. Appendix

### Appendix A: System Architecture Mind Map

```
Business Central Budget Control Extension
│
├── Initial Setup
│   ├── GL Budget Creation
│   │   ├── Define Dimensions
│   │   └── Import via Excel/Journal
│   │
│   └── Control Configuration
│       ├── Select Budget Name
│       ├── Enable Extension
│       └── Set Control Period
│           ├── Monthly
│           ├── Quarterly
│           └── Yearly
│
├── Core Functionalities
│   ├── Budget Check Logic
│   │   ├── Carry Forward Unutilized Figures
│   │   ├── Dimension-Level Control
│   │   └── Specific Start Dates
│   │
│   ├── Transaction Types
│   │   ├── Purchase Requisitions (Pre-Encumbrance)
│   │   ├── Purchase Orders (Encumbrance)
│   │   ├── Purchase Invoices (Consumption)
│   │   ├── Credit Memos (Reversal)
│   │   ├── Return Orders (Reversal)
│   │   └── Journal Entries (Consumption)
│   │
│   └── Threshold Actions
│       ├── Error (Stop Transaction)
│       └── Warning (Allow Proceed)
│
├── Commitment Accounting
│   ├── Pre-Encumbrance (Requisitions)
│   ├── Encumbrance (Released POs)
│   ├── Consumption (Posted Invoices)
│   └── Automatic Stage Transitions
│
├── Budget Statistics & Tracking
│   ├── Allocated Budget
│   ├── Carry Forward Amount
│   ├── Pre-Encumbrance Amount
│   ├── Encumbrance Amount
│   ├── Amount Used (Invoiced)
│   ├── Consumed Amount
│   ├── Available Balance
│   └── Utilization Percentage
│
├── Budget Adjustments
│   ├── Budget Journal Templates
│   │   ├── Transfer Templates
│   │   └── Revision Templates
│   │
│   ├── Budget Journal Batches
│   │   └── Template Override Options
│   │
│   ├── Budget Transfer Journal
│   │   ├── Transfer between Dimensions
│   │   └── Transfer between GLs
│   │
│   ├── Budget Revision Journal
│   │
│   └── Approval Workflows
│       ├── Simple Approval (Single Approver)
│       └── BC Workflow Integration (Multi-Step)
│
├── Standard BC Restrictions
│   ├── Edit Budget (Hidden)
│   ├── Import from Excel (Hidden)
│   └── Export to Excel (Hidden)
│
└── Advanced Features
    ├── GL Account Level Disabling
    ├── Item-to-GL Mapping
    │   ├── General Posting Setup
    │   └── Expense Category Toggle
    ├── Validation Log
    └── Reporting Metrics Tool
```

### Appendix B: Technical Architecture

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
|  +-- NGT_BudgetTransferJnlLine (50105)                              |
|  +-- NGT_BudgetRevisionJnlLine (50106)                              |
|  +-- NGT_BudgetValidationLog (50107)                                |
|  +-- NGT_PurchaseRequisition (50108)                                |
|  +-- NGT_PurchRequisitionLine (50109)                               |
|  +-- NGT_BudgetJournalTemplate (50110)                              |
|  +-- NGT_BudgetJournalBatch (50111)                                 |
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
|  +-- NGT_BudgetPeriodUtility (50110)                                |
|  +-- NGT_BudgetDimensionUtility (50111)                             |
|  +-- NGT_BudgetAccountMapper (50112)                                |
|  +-- NGT_BudgetSnapshotHelper (50113)                               |
|  +-- NGT_BudgetControlUtility (50114)                               |
|  +-- NGT_BudgetTransferPostUtil (50115)                             |
|  +-- NGT_BudgetRevisionPostUtil (50116)                             |
|  +-- NGT_BudgetPurchEventMgmt (50120)                               |
|  +-- NGT_BudgetGenJnlEventMgmt (50121)                              |
|  +-- NGT_BudgetJnlApprovalMgmt (50125)                              |
|  +-- NGT_BudgetJnlWFEventHandler (50126)                            |
+---------------------------------------------------------------------+
|  PAGES                                                               |
|  +-- NGT_BudgetTransferJournal (50100)                              |
|  +-- NGT_BudgetRevisionJournal (50101)                              |
|  +-- NGT_BudgetCommitmentEntries (50103)                            |
|  +-- NGT_BudgetStatisticsFactBox (50104)                            |
|  +-- NGT_BudgetStatisticsDashboard (50105)                          |
|  +-- NGT_BudgetValidationLog (50106)                                |
|  +-- NGT_BudgetControlSetup (50107)                                 |
|  +-- NGT_PurchBudgetFactBox (50109)                                 |
|  +-- NGT_PurchaseRequisition (50110)                                |
|  +-- NGT_PurchRequisitionSubform (50111)                            |
|  +-- NGT_PurchaseRequisitions (50112)                               |
|  +-- NGT_BudgetJnlTemplates (50116)                                 |
|  +-- NGT_BudgetJnlTemplateCard (50117)                              |
|  +-- NGT_BudgetJnlBatches (50118)                                   |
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

### Appendix C: Requirements Traceability Matrix

| Business Objective | Related Requirements |
|--------------------|----------------------|
| BO-001 (Prevent overruns) | FR-5.1.4, FR-5.4.2, FR-5.4.3, BR-001-006 |
| BO-002 (Real-time visibility) | FR-5.8.1, FR-5.8.2, FR-5.4.4 |
| BO-003 (Flexible management) | FR-5.5.1 to FR-5.5.8, FR-5.6.1 to FR-5.6.4 |
| BO-004 (Compliance) | FR-5.5.7, FR-5.9.1, SR-001 to SR-009, BR-017-021 |
| BO-005 (Multi-dimensional) | FR-5.2.1, FR-5.2.2 |
| BO-006 (Track commitments) | FR-5.3.1, FR-5.3.2, FR-5.3.3, BR-007-011 |
| BO-007 (Automate periods) | FR-5.1.2, FR-5.1.3 |

---

**End of Document**

*Document Version: 2.0*
*Last Updated: January 2026*
*Extension Version: BC 27 (SaaS Compatible)*
