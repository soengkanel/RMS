# System IDs Documentation

## Overview
This document provides a comprehensive list of all IDs and identification numbers used throughout the GuanYu system. These IDs are critical for tracking, auditing, reporting, and maintaining data integrity across different modules.

---

## 📊 Complete List of System IDs

### 1. Worker/Employee Identification

#### Worker ID (`worker_id`)
- **Format**: `WKR2025XXX`
- **Module**: Zone Management
- **Purpose**: Primary identifier for workers
- **Auto-generated**: Yes
- **Example**: `WKR2025001`, `WKR2025002`
- **Used in**: 
  - Worker management
  - ID card generation
  - Probation tracking
  - Document tracking
  - Invoice linking

#### Employee ID (`employee_id`)
- **Format**: `EMP2025XXX`
- **Module**: HR Management
- **Purpose**: Primary identifier for employees
- **Auto-generated**: Yes
- **Example**: `EMP2025001`, `EMP2025002`
- **Used in**:
  - Employee records
  - Payroll
  - HR management

---

### 2. Card Identification

#### Worker Card Number (`card_number`)
- **Format**: `{BuildingCode}-{FloorNumber}-{XXXX}`
- **Module**: Cards Management
- **Purpose**: Unique identifier for worker ID cards
- **Auto-generated**: Yes, when card is printed
- **Example**: `MB01-F1-0001`, `MB02-F3-0045`
- **Used in**:
  - Physical ID cards
  - Card tracking
  - Card replacement

#### Employee Card Number (`card_number`)
- **Format**: `EID2025XXXXXX`
- **Module**: Cards Management
- **Purpose**: Unique identifier for employee ID cards
- **Auto-generated**: Yes
- **Example**: `EID2025A3B4C5`
- **Used in**:
  - Employee ID cards
  - Access control

---

### 3. Document Tracking

#### Submission ID (`submission_id`)
- **Format**: `{Type}2025XXXXXX`
- **Module**: Document Tracking
- **Purpose**: Track document submissions
- **Auto-generated**: Yes
- **Example**: `VISA2025A1B2C3`, `PASS2025D4E5F6`
- **Used in**:
  - Document submission tracking
  - Status monitoring
  - Audit trail

#### Document Number (`document_number`)
- **Format**: Variable (user-defined)
- **Module**: Zone/HR Management
- **Purpose**: Store official document numbers
- **Auto-generated**: No
- **Example**: `K123456789` (passport), `V987654321` (visa)
- **Used in**:
  - Document records
  - Expiry tracking
  - Compliance

---

### 4. Financial Identification

#### Invoice Number (`invoice_number`)
- **Format**: `INV2025XXXXXX`
- **Module**: Billing
- **Purpose**: Unique invoice identifier
- **Auto-generated**: Yes
- **Example**: `INV2025A1B2C3`
- **Used in**:
  - Invoice generation
  - Payment tracking
  - Financial reporting

#### Official Receipt Number (`receipt_number`)
- **Format**: `OR-2025-XXX`
- **Module**: Billing
- **Purpose**: Official receipt tracking
- **Auto-generated**: Yes (sequential)
- **Example**: `OR-2025-001`, `OR-2025-002`
- **Used in**:
  - Official receipts
  - Tax documentation

#### Cash Receipt Number (`receipt_number`)
- **Format**: `CR-2025-XXX`
- **Module**: Billing
- **Purpose**: Cash receipt tracking
- **Auto-generated**: Yes (sequential)
- **Example**: `CR-2025-001`, `CR-2025-002`
- **Used in**:
  - Cash transactions
  - Payment records

#### Payment Voucher Number (`voucher_number`)
- **Format**: `PV-2025-XXX`
- **Module**: Billing
- **Purpose**: Payment voucher tracking
- **Auto-generated**: Yes (sequential)
- **Example**: `PV-2025-001`, `PV-2025-002`
- **Used in**:
  - Payment processing
  - Expense tracking

#### Payment Number (`payment_number`)
- **Format**: `PAY2025XXXXXX`
- **Module**: Payments
- **Purpose**: Payment transaction tracking
- **Auto-generated**: Yes
- **Example**: `PAY2025A1B2C3`
- **Used in**:
  - Payment records
  - Transaction history

---

### 5. Organizational Codes

#### Building Code (`building_code`)
- **Format**: Alphanumeric (e.g., `MB01`)
- **Module**: Zone Management
- **Purpose**: Identify buildings
- **Auto-generated**: No
- **Example**: `MB01` (Main Building 01)
- **Used in**:
  - Location tracking
  - Card number generation

#### Department Code (`department_code`)
- **Format**: 3-letter abbreviation
- **Module**: Zone/HR Management
- **Purpose**: Department identification
- **Auto-generated**: No
- **Example**: `OPS`, `HR`, `FIN`, `IT`
- **Used in**:
  - Organizational structure
  - Position assignment

#### Position Code (`position_code`)
- **Format**: 3-letter abbreviation
- **Module**: Zone/HR Management
- **Purpose**: Position identification
- **Auto-generated**: No
- **Example**: `WKR`, `MGR`, `SUP`, `CLK`
- **Used in**:
  - Role definition
  - Hierarchy management

#### Service Code (`service_code`)
- **Format**: Variable
- **Module**: Billing
- **Purpose**: Service charge identification
- **Auto-generated**: No
- **Example**: `SVC001`, `VISA-EXT`, `ID-REPLACE`
- **Used in**:
  - Service pricing
  - Invoice line items

---

### 6. System/Technical IDs

#### Tax ID (`tax_id`)
- **Format**: Government-defined
- **Module**: Company
- **Purpose**: Company tax identification
- **Auto-generated**: No
- **Used in**:
  - Tax reporting
  - Official documents

#### Correlation ID (`correlation_id`)
- **Format**: UUID-based
- **Module**: Audit Management
- **Purpose**: Link related audit events
- **Auto-generated**: Yes
- **Used in**:
  - Audit trail
  - Event correlation

#### Resource ID (`resource_id`)
- **Format**: Variable
- **Module**: Audit Management
- **Purpose**: Identify audit resources
- **Auto-generated**: Context-dependent
- **Used in**:
  - Audit logging
  - Resource tracking

---

## 📍 Where Worker ID is Used

### Critical Dependencies
1. **ID Card System** - Cannot function without worker IDs
2. **Document Tracking** - Links documents to specific workers
3. **Probation Management** - Tracks probation periods by worker
4. **Billing/Invoicing** - Associates charges with workers

### Pages/Modules Using Worker ID

#### ID Cards Module
- Worker ID Card List
- Worker ID Card Details
- Worker ID Card Form
- Worker ID Card Print
- Card Replacement Form
- Card Charges List
- Card Printing History

#### Worker Management
- Worker List (main display column)
- Worker Details (primary identifier)
- Worker Form (input field)
- Worker Delete Confirmation

#### Probation Management
- Probation List
- Probation Status
- Probation Extensions
- Probation Workflow
- Sync Worker Probation

#### Document Tracking
- Document Submission Form
- Document Submission Details

#### E-Forms Module
- Extension Application Form
- Certificate Request Form
- Extension/Certificate Smart Search
- Worker Selection

#### Billing/Invoice
- Invoice Form (worker_id field)
- Invoice Search

#### HR Module
- Position Details
- Floor Details

#### Reports & Dashboards
- ID Cards Dashboard
- Cards Dashboard

---

## 🔑 ID Generation Patterns

### Year-Based Pattern
Most IDs include the current year for easy identification:
- Format: `{PREFIX}{YEAR}{SEQUENCE}`
- Example: `WKR2025001`, `INV2025A1B2C3`

### Sequential Pattern
Used for official documents requiring sequential numbering:
- Format: `{PREFIX}-{YEAR}-{SEQUENCE}`
- Example: `OR-2025-001`, `PV-2025-002`

### Location-Based Pattern
Used for cards linked to physical locations:
- Format: `{BUILDING}-{FLOOR}-{SEQUENCE}`
- Example: `MB01-F1-0001`

### UUID-Based Pattern
Used for unique, non-sequential IDs:
- Format: `{PREFIX}{YEAR}{UUID_PARTIAL}`
- Example: `INV2025A1B2C3` (last 6 chars of UUID)

---

## 📈 Summary Statistics

- **Total Unique ID Types**: 25+
- **Auto-generated IDs**: 15
- **Manual Entry IDs**: 10
- **Year-based IDs**: 12
- **Sequential IDs**: 8
- **UUID-based IDs**: 6

---

## 🔧 Implementation Notes

### Best Practices
1. Always use the auto-generation feature when available
2. Never manually create IDs that should be auto-generated
3. Maintain consistent formatting across modules
4. Include year in ID for better organization
5. Use prefixes to identify ID types quickly

### ID Validation Rules
- Worker ID: Must be unique, format `WKR[YEAR][3-digit sequence]`
- Employee ID: Must be unique, format `EMP[YEAR][3-digit sequence]`
- Card Number: Must be unique within card type
- Invoice Number: Must be unique, cannot be changed after creation
- Receipt Numbers: Must be sequential within year

### Database Constraints
- All ID fields have unique constraints at database level
- Foreign key relationships maintain referential integrity
- Cascade rules prevent orphaned records

---

## 📝 Maintenance

### Adding New ID Types
1. Define format pattern
2. Implement auto-generation logic if needed
3. Add unique constraint in database
4. Update this documentation
5. Test generation and uniqueness

### Modifying Existing IDs
1. Check all dependencies
2. Plan migration strategy
3. Update generation logic
4. Test thoroughly
5. Update documentation

---

*Last Updated: August 2025*
*Document Version: 1.0*