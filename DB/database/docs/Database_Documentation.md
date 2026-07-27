# Healthcare Appointment Management System
## Database Architecture Documentation

**Architecture:** Microservice (7 independent databases)  
**Platform:** Microsoft SQL Server 2019+  
**Design:** Third Normal Form (3NF)  
**Last Updated:** July 2026

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Design Principles](#2-design-principles)
3. [Database Summary](#3-database-summary)
4. [AuthDB](#4-authdb)
5. [PatientDB](#5-patientdb)
6. [DoctorDB](#6-doctordb)
7. [AppointmentDB](#7-appointmentdb)
8. [BillingDB](#8-billingdb)
9. [NotificationDB](#9-notificationdb)
10. [AuditDB](#10-auditdb)
11. [Cross-Service Integration](#11-cross-service-integration)
12. [Naming Conventions](#12-naming-conventions)
13. [Performance Optimization](#13-performance-optimization)
14. [Deployment Instructions](#14-deployment-instructions)

---

## 1. Architecture Overview

```
┌─────────────┐  ┌─────────────┐  ┌──────────────────┐
│   AuthDB    │  │  PatientDB  │  │    DoctorDB      │
│  Identity   │  │ Demographics│  │ Provider Mgmt    │
│  RBAC/MFA   │  │  Insurance  │  │ Schedules/Slots  │
└──────┬──────┘  └──────┬──────┘  └────────┬─────────┘
       │                 │                   │
       │    ┌────────────┴───────────────────┘
       │    │
┌──────┴────┴────┐  ┌─────────────┐  ┌──────────────────┐
│ AppointmentDB  │  │  BillingDB  │  │ NotificationDB   │
│  Scheduling    │──│  Revenue    │  │  Communications  │
│  Clinical      │  │  Claims     │  │  Templates       │
└───────┬────────┘  └──────┬──────┘  └────────┬─────────┘
        │                  │                   │
        └──────────────────┴───────────────────┘
                           │
                    ┌──────┴──────┐
                    │   AuditDB   │
                    │  Compliance │
                    │  HIPAA Trail│
                    └─────────────┘
```

Each database is fully autonomous with:
- Independent schema ownership
- No cross-database foreign keys
- Application-layer reference integrity via GUIDs
- Independent deployment lifecycle


---

## 2. Design Principles

| Principle | Implementation |
|-----------|---------------|
| **3NF Normalization** | All data dependencies are on the full primary key only; no transitive dependencies |
| **Soft Delete** | `IsDeleted BIT DEFAULT(0)` on every table; records are never physically removed |
| **Optimistic Concurrency** | `ROWVERSION` column on every mutable table for conflict detection |
| **Sequential GUIDs** | `NEWSEQUENTIALID()` for clustered PKs reduces page splits and index fragmentation |
| **Audit Columns** | `CreatedDate`, `CreatedBy`, `UpdatedDate`, `UpdatedBy` on every table |
| **Filtered Indexes** | `WHERE IsDeleted = 0` on indexes excludes soft-deleted rows from query plans |
| **No Cross-DB FKs** | Cross-service references are `UNIQUEIDENTIFIER` columns without foreign key constraints |
| **Lookup Tables** | Reference data normalized into separate tables with code + name pattern |
| **Check Constraints** | Business rules enforced at the database level (date ranges, amounts, enum values) |
| **HIPAA Compliance** | PHI fields identified; AuditDB tracks all read/write access to patient data |

---

## 3. Database Summary

| Database | Purpose | Tables | Indexes | Lookup Tables |
|----------|---------|--------|---------|---------------|
| **AuthDB** | Authentication, authorization, RBAC, MFA, sessions | 11 | 17 | Role, Permission |
| **PatientDB** | Patient demographics, insurance, allergies, vitals, meds | 15 | 16 | Gender, BloodType, MaritalStatus, AllergyType, AllergySeverity, InsuranceProvider, Medication |
| **DoctorDB** | Provider profiles, specialties, schedules, availability | 12 | 17 | Specialty, Department, QualificationType, LeaveType |
| **AppointmentDB** | Scheduling lifecycle, clinical notes, prescriptions | 13 | 21 | AppointmentType, AppointmentStatus, CancellationReason, RecurrencePattern |
| **BillingDB** | Invoicing, payments, insurance claims, refunds | 10 | 19 | ServiceCode, TaxRate, PaymentMethod |
| **NotificationDB** | Multi-channel communications, templates, preferences | 8 | 14 | NotificationChannel, NotificationEventType |
| **AuditDB** | Compliance logging, security events, API access | 8 | 22 | AuditService, AuditAction |

**Total:** 77 tables, 126 indexes across 7 databases.


---

## 4. AuthDB

**Purpose:** Central identity store for all system users. Manages authentication credentials, role-based access control (RBAC), multi-factor authentication, token lifecycle, and active sessions.

### Tables

| Table | Purpose |
|-------|---------|
| `Role` | Named roles in the RBAC system (Admin, Doctor, Patient, Receptionist, etc.) |
| `Permission` | Granular permission keys grouped by category |
| `RolePermission` | Many-to-many: which permissions each role grants |
| `User` | Central identity record with credentials and profile |
| `UserRole` | Many-to-many: role assignments per user with optional expiry |
| `UserClaim` | Key-value claims enriching JWT tokens |
| `RefreshToken` | Hashed refresh tokens with rotation chain support |
| `MfaConfiguration` | Per-user TOTP/SMS/Email MFA settings |
| `UserSession` | Active login sessions for server-side invalidation |
| `PasswordResetToken` | Time-limited password reset tokens |
| `EmailVerificationToken` | Email confirmation tokens for registration |

### Key Relationships
- `User` → `UserRole` → `Role` → `RolePermission` → `Permission`
- `User` → `RefreshToken`, `MfaConfiguration`, `UserSession`

---

## 5. PatientDB

**Purpose:** Stores all patient domain data including demographics, insurance policies, allergies, medical history, medications, vitals, and documents. Contains Protected Health Information (PHI) subject to HIPAA.

### Tables

| Table | Purpose |
|-------|---------|
| `Gender` | Lookup: gender reference values |
| `BloodType` | Lookup: blood type codes |
| `MaritalStatus` | Lookup: marital status codes |
| `AllergyType` | Lookup: allergy classification (Drug, Food, Environmental) |
| `AllergySeverity` | Lookup: severity levels (Mild through Life-Threatening) |
| `InsuranceProvider` | Lookup: insurance company master data |
| `Patient` | Core demographic record (MRN, name, DOB, address, phone) |
| `EmergencyContact` | Priority-ordered emergency contacts per patient |
| `PatientInsurance` | Insurance policies with coverage details and copays |
| `PatientAllergy` | Known allergies with severity and reactions |
| `MedicalHistory` | Chronic conditions and diagnoses with ICD-10 codes |
| `Medication` | Lookup: known medications with NDC codes |
| `PatientMedication` | Current/past medications with dosage and frequency |
| `VitalSign` | Point-in-time vital measurements (BP, HR, SpO2, weight) |
| `PatientDocument` | Metadata for uploaded documents (files in blob storage) |

### Key Relationships
- `Patient` → lookup FKs: `Gender`, `BloodType`, `MaritalStatus`
- `Patient` → `EmergencyContact`, `PatientInsurance`, `PatientAllergy`, `MedicalHistory`, `PatientMedication`, `VitalSign`, `PatientDocument`

---

## 6. DoctorDB

**Purpose:** Provider management including professional profiles, multi-specialty support, credential verification, recurring work schedules, concrete availability slot generation, and leave management.

### Tables

| Table | Purpose |
|-------|---------|
| `Specialty` | Lookup: medical specialties (Cardiology, Neurology, etc.) |
| `Department` | Lookup: hospital departments with location info |
| `QualificationType` | Lookup: credential categories (MD, Board Cert, Fellowship) |
| `LeaveType` | Lookup: leave categories (Annual, Sick, Conference) |
| `Doctor` | Core provider record with license, NPI, fees, and status |
| `DoctorSpecialty` | Many-to-many: all specialties held by a doctor |
| `DoctorQualification` | Credentials with verification status and documents |
| `WorkSchedule` | Named recurring schedule definitions with date ranges |
| `WorkScheduleDay` | Per-day-of-week time blocks within a schedule |
| `AvailabilitySlot` | Pre-generated bookable time slots for specific dates |
| `DoctorLeave` | Leave requests with approval workflow |
| `DoctorRating` | Post-appointment patient reviews and ratings |

### Key Relationships
- `Doctor` → `Department`, `Specialty` (primary)
- `Doctor` → `DoctorSpecialty`, `DoctorQualification`
- `Doctor` → `WorkSchedule` → `WorkScheduleDay`
- `Doctor` + `WorkSchedule` → `AvailabilitySlot`
- `Doctor` → `DoctorLeave`, `DoctorRating`


---

## 7. AppointmentDB

**Purpose:** The central orchestration database managing the full appointment lifecycle from booking through completion, including clinical documentation (SOAP notes), prescriptions, waiting lists, and cancellation/reschedule tracking.

### Tables

| Table | Purpose |
|-------|---------|
| `AppointmentType` | Lookup: visit types with default durations |
| `AppointmentStatus` | Lookup: lifecycle states (Pending → Completed/Cancelled) |
| `CancellationReason` | Lookup: standardized cancellation reason codes |
| `RecurrencePattern` | Lookup: recurrence intervals for chronic follow-ups |
| `Appointment` | Core scheduling record linking patient, doctor, slot, and status |
| `AppointmentStatusHistory` | Immutable audit of every status transition |
| `AppointmentCancellation` | Detailed cancellation record with late-fee tracking |
| `AppointmentReschedule` | Original vs new slot for every reschedule event |
| `AppointmentCheckIn` | Patient arrival, queue position, and wait times |
| `WaitingList` | Queue for patients waiting for slot availability |
| `ClinicalNote` | SOAP-structured encounter notes with signing workflow |
| `Prescription` | Medication orders issued during appointments |
| `AppointmentDocument` | Supporting documents (referrals, lab orders) |

### Appointment Status Lifecycle

```
Pending → Confirmed → Reminded → Checked In → In Progress → Completed
    │         │                                                    
    ├─→ On Hold ──→ Confirmed                                    
    ├─→ Cancelled                                                 
    └─→ Rescheduled → (new appointment created)                   
                                                                   
Checked In → No Show (if patient doesn't see doctor)             
```

---

## 8. BillingDB

**Purpose:** Complete revenue cycle management including charge capture, invoice generation, multi-payer support (patient + insurance), payment processing, refunds, insurance claim adjudication, and installment payment plans.

### Tables

| Table | Purpose |
|-------|---------|
| `ServiceCode` | Lookup: CPT/HCPCS codes with standard pricing |
| `TaxRate` | Lookup: jurisdiction-specific tax rates |
| `PaymentMethod` | Lookup: accepted payment tenders |
| `InsuranceClaim` | Insurance claim submission and adjudication tracking |
| `Invoice` | Core billing record (one per appointment) with computed outstanding balance |
| `InvoiceLineItem` | Per-service charge lines with quantity, discount, and tax |
| `Payment` | Individual payment transactions against invoices |
| `Refund` | Refund records linked to original payments |
| `PaymentPlan` | Installment plans for large balances |
| `InsuranceClaimLineItem` | Per-service adjudication detail for insurance claims |

### Invoice Status Flow

```
Draft → Issued → PartiallyPaid → Paid
                 └─→ Overdue
                 └─→ Void
                 └─→ Refunded
```

---

## 9. NotificationDB

**Purpose:** Manages all outbound communications across multiple channels (Email, SMS, Push, In-App, WhatsApp). Supports templated messages, scheduled dispatch, retry logic, delivery tracking, and user preference/opt-out management for CAN-SPAM/TCPA compliance.

### Tables

| Table | Purpose |
|-------|---------|
| `NotificationChannel` | Lookup: delivery channels (Email, SMS, Push, InApp, WhatsApp) |
| `NotificationEventType` | Lookup: business events triggering notifications (21 event types) |
| `NotificationTemplate` | Handlebars-style templates per event × channel × language |
| `Notification` | Core dispatch record with scheduling, status, and retry tracking |
| `NotificationDeliveryLog` | Immutable per-attempt delivery results from gateways |
| `UserNotificationPreference` | Per-user channel × event opt-in/out with quiet hours |
| `NotificationOptOut` | Global/per-channel unsubscribe records for compliance |
| `InAppNotification` | Portal bell-icon notifications with read tracking and deep links |

---

## 10. AuditDB

**Purpose:** Centralized, append-only audit store for HIPAA compliance. Captures every data change, security event, PHI access, API request, data export, and system health event across all 7 microservices. Records are never updated or deleted.

### Tables

| Table | Purpose |
|-------|---------|
| `AuditService` | Lookup: microservice identifiers producing audit records |
| `AuditAction` | Lookup: standardized action verbs (CREATE, READ, UPDATE, DELETE, LOGIN, etc.) |
| `AuditLog` | Core change-tracking with before/after JSON values |
| `SecurityEvent` | Dedicated security events (logins, lockouts, MFA, role changes) |
| `DataAccessLog` | HIPAA §164.312(b) PHI access tracking per patient |
| `ApiAccessLog` | Every inbound API request with duration and status code |
| `DataExportLog` | Tracks all patient data exports (CSV, PDF, reports) |
| `SystemHealthLog` | Service health checks, job outcomes, configuration changes |

### HIPAA Compliance Coverage

| HIPAA Requirement | AuditDB Table |
|-------------------|---------------|
| §164.312(b) - Audit Controls | `AuditLog`, `DataAccessLog` |
| §164.312(d) - Person Authentication | `SecurityEvent` |
| §164.308(a)(1)(ii)(D) - Information System Activity Review | `ApiAccessLog`, `SystemHealthLog` |
| §164.312(a)(1) - Access Control | `SecurityEvent` (role/permission changes) |
| §164.312(c)(1) - Integrity | `AuditLog` (OldValues/NewValues change diff) |


---

## 11. Cross-Service Integration

Since no cross-database foreign keys exist, service boundaries are bridged via **UNIQUEIDENTIFIER reference columns** resolved at the application layer.

| Source Service | Reference Column | Target Service | Target Entity |
|----------------|-----------------|----------------|---------------|
| PatientDB.Patient | `UserId` | AuthDB | User |
| DoctorDB.Doctor | `UserId` | AuthDB | User |
| AppointmentDB.Appointment | `PatientId` | PatientDB | Patient |
| AppointmentDB.Appointment | `DoctorId` | DoctorDB | Doctor |
| AppointmentDB.Appointment | `AvailabilitySlotId` | DoctorDB | AvailabilitySlot |
| BillingDB.Invoice | `PatientId` | PatientDB | Patient |
| BillingDB.Invoice | `DoctorId` | DoctorDB | Doctor |
| BillingDB.Invoice | `AppointmentId` | AppointmentDB | Appointment |
| NotificationDB.Notification | `RecipientUserId` | AuthDB | User |
| DoctorDB.DoctorRating | `PatientId` | PatientDB | Patient |
| DoctorDB.DoctorRating | `AppointmentId` | AppointmentDB | Appointment |

### Integration Patterns

1. **Event-Driven:** Services publish domain events (e.g., `AppointmentBooked`) to a message broker; consumers react asynchronously.
2. **API Composition:** Aggregator services call multiple microservice APIs to compose views.
3. **Saga Pattern:** Multi-step workflows (e.g., booking an appointment that triggers billing and notification) use choreography or orchestration sagas.
4. **Data Replication:** Critical reference data (patient name, doctor name) may be denormalized into consuming services for read performance.

---

## 12. Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Database | PascalCase + `DB` suffix | `AppointmentDB` |
| Table | PascalCase (singular noun) | `PatientAllergy` |
| Column | PascalCase | `AppointmentDate` |
| Primary Key constraint | `PK_TableName` | `PK_Appointment` |
| Foreign Key constraint | `FK_Table_ReferenceTable` | `FK_Appointment_AppointmentType` |
| Unique constraint | `UQ_Table_Column` | `UQ_Patient_PatientNumber` |
| Check constraint | `CK_Table_Rule` | `CK_Invoice_SubTotal` |
| Default constraint | `DF_Table_Column` | `DF_Patient_IsActive` |
| Non-clustered index | `IX_Table_Column(s)` | `IX_Appointment_PatientId_AppointmentDate` |
| Lookup table | Singular noun | `AppointmentStatus` |

---

## 13. Performance Optimization

### Index Strategy

| Technique | Purpose |
|-----------|---------|
| **Filtered Indexes** (`WHERE IsDeleted = 0`) | Excludes soft-deleted rows from query plans, reducing I/O |
| **INCLUDE Columns** | Covers frequent queries without key lookups (covering indexes) |
| **NEWSEQUENTIALID()** | Sequential GUIDs minimize random I/O and page splits on INSERT |
| **Composite Indexes** | Multi-column indexes match common query predicate patterns |
| **Computed Persisted Columns** | `Invoice.OutstandingAmount` avoids recalculation in every query |

### Database Settings

| Setting | Value | Rationale |
|---------|-------|-----------|
| `RECOVERY FULL` | All DBs | Point-in-time restore capability |
| `AUTO_SHRINK OFF` | All DBs | Prevents performance-degrading autoshrink operations |
| `READ_COMMITTED_SNAPSHOT ON` | All except AuditDB | Readers don't block writers (MVCC) |
| `ALLOW_SNAPSHOT_ISOLATION ON` | All except AuditDB | Supports long-running reports without blocking |
| `AUTO_CREATE_STATISTICS ON` | All DBs | Query optimizer has accurate cardinality estimates |

### Concurrency

- **Optimistic Concurrency:** Every mutable table has a `ROWVERSION` column. Application checks the row version before UPDATE; mismatch = concurrency conflict returned to client.
- **RCSI (Read Committed Snapshot Isolation):** Default isolation reads a consistent snapshot without taking shared locks, eliminating reader-writer deadlocks.

---

## 14. Deployment Instructions

### Prerequisites

- SQL Server 2019 or later (Developer, Standard, or Enterprise edition)
- Sufficient disk at `C:\SQLData\` or modify file paths in scripts
- `sysadmin` role for the executing account

### Execution Order (per database)

Run scripts in numeric order for each database:

```
1. 01_CreateDatabase.sql   — Creates database and filegroups
2. 02_CreateTables.sql     — Creates all tables, keys, and constraints
3. 03_CreateIndexes.sql    — Creates non-clustered indexes
4. 04_SeedData.sql         — Seeds lookup tables and sample data
```

### Recommended Deployment Sequence

```
1. AuthDB        (no dependencies)
2. PatientDB     (no dependencies)
3. DoctorDB      (no dependencies)
4. AppointmentDB (no dependencies — cross-refs are app-layer)
5. BillingDB     (no dependencies)
6. NotificationDB (no dependencies)
7. AuditDB       (no dependencies)
```

All databases are independent and can be deployed in any order or in parallel.

### SSMS Execution

1. Open SQL Server Management Studio
2. Connect to target SQL Server instance
3. Open each `.sql` file in order
4. Execute (F5) against the `master` database (each script contains its own `USE` statement)

### Quick Deploy (PowerShell)

```powershell
$server = "localhost"
$databases = @("AuthDB","PatientDB","DoctorDB","AppointmentDB","BillingDB","NotificationDB","AuditDB")

foreach ($db in $databases) {
    $path = ".\database\$db"
    Get-ChildItem "$path\*.sql" | Sort-Object Name | ForEach-Object {
        Write-Host "Executing: $($_.FullName)"
        sqlcmd -S $server -E -i $_.FullName
    }
}
```

### Post-Deployment Verification

```sql
-- Verify all databases exist
SELECT name, state_desc, create_date
FROM sys.databases
WHERE name IN ('AuthDB','PatientDB','DoctorDB','AppointmentDB','BillingDB','NotificationDB','AuditDB');

-- Verify table counts per database
EXEC sp_MSforeachdb @command1 = '
    IF ''?'' IN (''AuthDB'',''PatientDB'',''DoctorDB'',''AppointmentDB'',''BillingDB'',''NotificationDB'',''AuditDB'')
    BEGIN
        USE [?]
        SELECT DB_NAME() AS DatabaseName, COUNT(*) AS TableCount
        FROM sys.tables WHERE is_ms_shipped = 0
    END'
```

---

## File Structure

```
database/
├── AuthDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── PatientDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── DoctorDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── AppointmentDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── BillingDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── NotificationDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
├── AuditDB/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_CreateIndexes.sql
│   └── 04_SeedData.sql
└── docs/
    ├── ER_Diagrams.md
    └── Database_Documentation.md
```

---

*End of documentation.*
