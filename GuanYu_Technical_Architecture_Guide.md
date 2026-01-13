# GuanYu Technical Architecture Guide

## System Overview
GuanYu is a **multi-tenant worker management system** built with Django, designed for managing foreign workers, employees, and related documentation in Cambodia. The system provides comprehensive HR management, billing, document tracking, and compliance features.

## Architecture

### Technology Stack
- **Backend**: Django 5.2.1 with Python
- **Database**: PostgreSQL with multi-tenant schemas
- **Frontend**: Bootstrap 5, Tailwind CSS
- **Authentication**: Django Auth with role-based access control
- **Multi-tenancy**: django-tenants for schema isolation

### Multi-Tenant Architecture
- **Tenant Model**: Each company operates in isolated schema
- **Shared Apps**: User management, authentication, company models
- **Tenant Apps**: Workers, HR, billing, documents, cards
- **Domain Routing**: Subdomain-based tenant identification (kk.localhost, osm.localhost)

## Core Modules

### 1. Worker Management (`zone/`)
- **Models**: Worker, Building, Floor, Zone, ProbationPeriod
- **Features**:
  - Worker registration with encrypted personal data
  - Document management (passport, visa, work permit)
  - Probation tracking and extension workflows
  - Excel import/export with validation
  - SinoSecu passport scanner integration
  - Photo capture and storage

### 2. HR Management (`hr/`)
- **Models**: Employee, Department, Position
- **Features**:
  - Employee profiles with encrypted fields
  - Department and position management
  - Staff reporting and analytics
  - Foreign/Khmer worker categorization

### 3. Billing System (`billing/`)
- **Models**: Invoice, Service, PaymentVoucher, OfficialReceipt
- **Features**:
  - Service-based invoicing
  - Payment tracking and vouchers
  - Official receipts generation
  - Workflow states (draft, pending, approved, paid)
  - Tax calculation and reporting

### 4. Card Management (`cards/`)
- **Models**: EmployeeIDCard, WorkerIDCard, CardReplacement
- **Features**:
  - ID card generation with QR codes
  - VIP card designs
  - Card replacement workflow
  - Batch printing capabilities
  - Card charge tracking

### 5. Document Tracking (`document_tracking/`)
- **Models**: DocumentSubmission, DocumentType
- **Features**:
  - Document submission workflows
  - Extension of stay processing
  - Multi-worker document batching
  - Status tracking (pending, processing, completed)

### 6. E-Forms (`eform/`)
- **Models**: CertificateRequest, ExtensionRequest
- **Features**:
  - Electronic form generation
  - Certificate requests
  - Extension applications
  - Smart search functionality
  - Print-ready form templates

### 7. Audit Management (`audit_management/`)
- **Models**: AuditLog, UserSession
- **Features**:
  - Comprehensive activity logging
  - User session tracking
  - Security event monitoring
  - Audit reports generation

## Security Features

### Data Encryption
- **Encrypted Fields**: Personal information, phone numbers, addresses
- **File Encryption**: Document and photo storage
- **Key Management**: Environment-based encryption keys with backup support

### Access Control
- **Role-Based**: Admin, Manager, User roles
- **Permission System**: Granular module and action permissions
- **Tenant Isolation**: Complete data separation between companies

### Audit Trail
- All CRUD operations logged
- User session tracking
- Failed login attempts monitoring
- Security event logging

## Recent Features

### Import/Export Worker System
- **Excel Template**: Standardized worker data format
- **Validation**: Pre-import data validation
- **Batch Processing**: Multi-worker import capability
- **Document Embedding**: Base64 encoded documents in Excel
- **Error Handling**: Detailed validation feedback

## API Integrations

### SinoSecu Scanner
- Passport scanning and OCR
- Automatic data extraction
- Worker profile population
- Document verification

## Database Schema & Data Relationships

### Entity Relationship Diagram (ERD)

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000', 'primaryBorderColor':'#000', 'lineColor':'#000'}}}%%
erDiagram
    COMPANY ||--o{ WORKER : has
    COMPANY ||--o{ EMPLOYEE : has
    COMPANY ||--o{ INVOICE : creates
    
    WORKER ||--o{ DOCUMENT : owns
    WORKER ||--|| ID_CARD : has
    WORKER ||--o{ PROBATION : has
    
    EMPLOYEE ||--|| ID_CARD : has
    EMPLOYEE }|--|| DEPARTMENT : in
    
    INVOICE ||--o{ SERVICE : includes
    INVOICE ||--o{ PAYMENT : gets
    
    USER ||--|| PROFILE : has
    USER ||--o{ AUDIT_LOG : logs
```

### Key Data Models

#### Worker Model Structure
```
Worker
├── Personal Information
│   ├── worker_id (unique)
│   ├── first_name (encrypted)
│   ├── last_name (encrypted)
│   ├── dob
│   ├── nationality
│   └── gender
├── Contact Information
│   ├── phone_number (encrypted)
│   ├── email (encrypted)
│   └── address (encrypted)
├── Location Assignment
│   ├── zone (FK)
│   ├── building (FK)
│   └── floor (FK)
├── Employment Details
│   ├── position (FK)
│   ├── department (FK)
│   ├── status (active/inactive/suspended)
│   ├── is_vip (boolean)
│   └── date_joined
└── Related Objects
    ├── documents (1:N)
    ├── probation_periods (1:N)
    ├── id_cards (1:N)
    └── submissions (M:N)
```

#### Document Hierarchy
```
Document
├── document_type (passport/visa/work_permit)
├── document_number (encrypted)
├── issue_date
├── expiry_date
├── issuing_authority
├── file (encrypted)
└── worker (FK)
```

### Key Relationships
- **Company** → Multiple **Workers/Employees** (One-to-Many)
- **Worker** → **ProbationPeriod**, **Documents**, **IDCard** (One-to-Many)
- **Worker** → **Zone**, **Building**, **Floor** (Many-to-One)
- **Invoice** → **Services**, **PaymentVoucher** (One-to-Many)
- **DocumentSubmission** → Multiple **Workers** (Many-to-Many)
- **User** → **UserProfile** (One-to-One)

## System Flow Diagrams

### 1. Worker Registration Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TD
    A[Start] --> B[Input Data]
    B --> C{Valid?}
    C -->|No| B
    C -->|Yes| D{Duplicate?}
    D -->|Yes| B
    D -->|No| E[Save]
    E --> F[Add Photo]
    F --> G[Add Docs]
    G --> H[Set Probation]
    H --> I[Complete]
    
    style C fill:#e0e0e0
    style D fill:#e0e0e0
```

### 2. Excel Import with OCR Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TD
    A[Upload Excel] --> B{Has Images?}
    B -->|Yes| C[OCR/MRZ]
    B -->|No| D[Text Only]
    C --> E[Merge Data]
    D --> E
    E --> F{Valid?}
    F -->|Yes| G[Import]
    F -->|No| H[Error]
    G --> I[Complete]
    H --> I
    
    style B fill:#e0e0e0
    style F fill:#e0e0e0
```

### 3. Document Submission Workflow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart LR
    A[Create] --> B[Submit]
    B --> C{Review}
    C -->|OK| D[Process]
    C -->|No| E[Reject]
    D --> F{Done?}
    F -->|Yes| G[Complete]
    F -->|No| D
    
    style C fill:#e0e0e0
    style F fill:#e0e0e0
```

### 4. ID Card Generation Process

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TD
    A[Worker] --> B{Type?}
    B -->|VIP| C[VIP Card]
    B -->|Regular| D[Normal Card]
    C --> E[Generate]
    D --> E
    E --> F[Print]
    F --> G[Deliver]
    
    style B fill:#e0e0e0
```

### 5. Multi-Tenant Architecture

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TB
    PUB[Shared]
    PUB --> T1[KK Co.]
    PUB --> T2[OSM Co.]
    PUB --> T3[Others]
    
    T1 --> D1[(KK DB)]
    T2 --> D2[(OSM DB)]
    T3 --> D3[(... DB)]
    
    style PUB fill:#e0e0e0
    style D1 fill:#f5f5f5
    style D2 fill:#f5f5f5
    style D3 fill:#f5f5f5
```

### 6. Multi-Tenant Data Isolation Model

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
erDiagram
    GROUP ||--o{ TENANT : owns
    TENANT ||--o{ DOMAIN : has
    USER ||--o{ ACCESS : has
    TENANT ||--o{ ACCESS : grants
```

### 7. Tenant Provisioning Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TD
    A[Request] --> B{Valid?}
    B -->|No| C[Error]
    B -->|Yes| D[Create Schema]
    D --> E[Setup]
    E --> F[Ready]
    
    style B fill:#e0e0e0
    style C fill:#d0d0d0
    style F fill:#f5f5f5
```

### 8. Multi-Tenant Request Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
sequenceDiagram
    User->>App: Request
    App->>DB: Get Tenant
    DB-->>App: Data
    App-->>User: Response
```

### 6. Authentication & Authorization Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart TD
    A[Login] --> B{Valid?}
    B -->|No| C[Deny]
    B -->|Yes| D[Session]
    D --> E{Active?}
    E -->|No| C
    E -->|Yes| F[Access]
    
    style B fill:#e0e0e0
    style E fill:#e0e0e0
```

### 7. Billing Workflow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
stateDiagram-v2
    [*] --> Draft
    Draft --> Pending
    Pending --> Approved
    Pending --> Rejected
    Rejected --> Draft
    Approved --> Paid
    Paid --> [*]
```

### 8. Data Encryption Flow

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000'}}}%%
flowchart LR
    A[Input] --> B[Encrypt]
    B --> C[(Store)]
    C --> D{Auth?}
    D -->|Yes| E[Decrypt]
    D -->|No| F[Deny]
    
    style C fill:#f5f5f5
    style D fill:#e0e0e0
```

## Deployment

### Environment Variables
```bash
SECRET_KEY          # Django secret key
DEBUG               # Debug mode flag
ALLOWED_HOSTS       # Allowed host domains
DB_NAME             # PostgreSQL database
DB_USER             # Database user
DB_PASSWORD         # Database password
ENCRYPTION_KEY      # Data encryption key
```

### Setup Commands
```bash
python tenant_setup.py                    # Initialize tenants
python manage.py generate_access_control  # Setup roles/permissions
python load_services_clean.py --all       # Load service charges
```

## Performance Optimizations
- Database indexing on frequently queried fields
- Pagination for large datasets
- Efficient queryset optimization with select/prefetch_related
- Static file compression and caching
- Tenant schema caching

## Monitoring & Maintenance
- Audit log cleanup commands
- Database backup recommendations
- Session management utilities
- Performance monitoring endpoints

## Development Workflow
1. Feature branches from main
2. Multi-tenant testing (kk/osm subdomains)
3. Migration management per tenant
4. Role-based testing scenarios

## Support & Contact
For technical issues, refer to system logs in `logs/security.log` or contact the development team.
## 📄 License
This project is licensed under **Next Generation Technology Co., Ltd.**

---

**Built with ❤️ by Next Generation Technology**
