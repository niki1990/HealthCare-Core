# Healthcare Appointment Management System — ER Diagrams

All diagrams are written in [Mermaid](https://mermaid.js.org/) `erDiagram` syntax.
Render them in any Mermaid-compatible viewer (VS Code Mermaid extension, mermaid.live, GitHub, etc.)

---

## 1. AuthDB — Authentication & Authorization

```mermaid
erDiagram
    Role {
        UNIQUEIDENTIFIER RoleId PK
        NVARCHAR RoleName
        NVARCHAR Description
        BIT IsActive
        DATETIME2 CreatedDate
        NVARCHAR CreatedBy
        DATETIME2 UpdatedDate
        NVARCHAR UpdatedBy
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    Permission {
        UNIQUEIDENTIFIER PermissionId PK
        NVARCHAR PermissionKey UK
        NVARCHAR Category
        NVARCHAR Description
        BIT IsActive
        DATETIME2 CreatedDate
        NVARCHAR CreatedBy
        DATETIME2 UpdatedDate
        NVARCHAR UpdatedBy
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    RolePermission {
        UNIQUEIDENTIFIER RolePermissionId PK
        UNIQUEIDENTIFIER RoleId FK
        UNIQUEIDENTIFIER PermissionId FK
        DATETIME2 CreatedDate
        NVARCHAR CreatedBy
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    User {
        UNIQUEIDENTIFIER UserId PK
        NVARCHAR Username UK
        NVARCHAR Email
        NVARCHAR NormalizedEmail UK
        NVARCHAR PasswordHash
        NVARCHAR PasswordSalt
        NVARCHAR FirstName
        NVARCHAR LastName
        NVARCHAR PhoneNumber
        BIT EmailConfirmed
        BIT IsActive
        BIT IsLocked
        DATETIME2 LockoutEnd
        INT FailedLoginAttempts
        DATETIME2 LastLoginDate
        NVARCHAR ExternalProvider
        DATETIME2 CreatedDate
        NVARCHAR CreatedBy
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    UserRole {
        UNIQUEIDENTIFIER UserRoleId PK
        UNIQUEIDENTIFIER UserId FK
        UNIQUEIDENTIFIER RoleId FK
        DATETIME2 AssignedDate
        DATETIME2 ExpiryDate
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    UserClaim {
        UNIQUEIDENTIFIER UserClaimId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR ClaimType
        NVARCHAR ClaimValue
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    RefreshToken {
        UNIQUEIDENTIFIER RefreshTokenId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR TokenHash
        NVARCHAR IpAddress
        DATETIME2 IssuedAt
        DATETIME2 ExpiresAt
        BIT IsRevoked
        DATETIME2 RevokedAt
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    MfaConfiguration {
        UNIQUEIDENTIFIER MfaConfigId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR MfaType
        BIT IsEnabled
        NVARCHAR SecretKey
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    UserSession {
        UNIQUEIDENTIFIER SessionId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR SessionToken
        NVARCHAR IpAddress
        NVARCHAR DeviceType
        DATETIME2 LoginAt
        DATETIME2 LastActivityAt
        BIT IsActive
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    PasswordResetToken {
        UNIQUEIDENTIFIER PasswordResetTokenId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR TokenHash
        DATETIME2 ExpiresAt
        BIT IsUsed
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    EmailVerificationToken {
        UNIQUEIDENTIFIER EmailVerificationTokenId PK
        UNIQUEIDENTIFIER UserId FK
        NVARCHAR Email
        NVARCHAR TokenHash
        DATETIME2 ExpiresAt
        BIT IsVerified
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    Role ||--o{ RolePermission : "has"
    Permission ||--o{ RolePermission : "granted via"
    User ||--o{ UserRole : "assigned"
    Role ||--o{ UserRole : "assigned to"
    User ||--o{ UserClaim : "has"
    User ||--o{ RefreshToken : "owns"
    User ||--o{ MfaConfiguration : "configures"
    User ||--o{ UserSession : "creates"
    User ||--o{ PasswordResetToken : "requests"
    User ||--o{ EmailVerificationToken : "verifies via"
```

---

## 2. PatientDB — Patient Management

```mermaid
erDiagram
    Gender {
        UNIQUEIDENTIFIER GenderId PK
        NVARCHAR GenderCode UK
        NVARCHAR GenderName
    }

    BloodType {
        UNIQUEIDENTIFIER BloodTypeId PK
        NVARCHAR BloodTypeCode UK
        NVARCHAR BloodTypeName
    }

    MaritalStatus {
        UNIQUEIDENTIFIER MaritalStatusId PK
        NVARCHAR StatusCode UK
        NVARCHAR StatusName
    }

    AllergyType {
        UNIQUEIDENTIFIER AllergyTypeId PK
        NVARCHAR TypeCode UK
        NVARCHAR TypeName
    }

    AllergySeverity {
        UNIQUEIDENTIFIER AllergySeverityId PK
        NVARCHAR SeverityCode UK
        NVARCHAR SeverityName
        INT SeverityLevel
    }

    InsuranceProvider {
        UNIQUEIDENTIFIER InsuranceProviderId PK
        NVARCHAR ProviderName
        NVARCHAR ProviderCode UK
        NVARCHAR ContactPhone
        BIT IsActive
    }

    Patient {
        UNIQUEIDENTIFIER PatientId PK
        UNIQUEIDENTIFIER UserId UK
        NVARCHAR PatientNumber UK
        NVARCHAR FirstName
        NVARCHAR LastName
        DATE DateOfBirth
        UNIQUEIDENTIFIER GenderId FK
        UNIQUEIDENTIFIER MaritalStatusId FK
        UNIQUEIDENTIFIER BloodTypeId FK
        NVARCHAR PrimaryPhone
        NVARCHAR Email
        NVARCHAR AddressLine1
        NVARCHAR City
        NVARCHAR Country
        BIT IsActive
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    EmergencyContact {
        UNIQUEIDENTIFIER EmergencyContactId PK
        UNIQUEIDENTIFIER PatientId FK
        NVARCHAR FirstName
        NVARCHAR LastName
        NVARCHAR Relationship
        NVARCHAR PrimaryPhone
        BIT IsPrimary
        INT Priority
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    PatientInsurance {
        UNIQUEIDENTIFIER PatientInsuranceId PK
        UNIQUEIDENTIFIER PatientId FK
        UNIQUEIDENTIFIER InsuranceProviderId FK
        NVARCHAR PolicyNumber
        NVARCHAR GroupNumber
        DATE EffectiveDate
        DATE ExpiryDate
        DECIMAL CopayAmount
        BIT IsPrimary
        BIT IsActive
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    PatientAllergy {
        UNIQUEIDENTIFIER PatientAllergyId PK
        UNIQUEIDENTIFIER PatientId FK
        UNIQUEIDENTIFIER AllergyTypeId FK
        UNIQUEIDENTIFIER AllergySeverityId FK
        NVARCHAR AllergenName
        NVARCHAR ReactionDescription
        DATE OnsetDate
        BIT IsActive
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    MedicalHistory {
        UNIQUEIDENTIFIER MedicalHistoryId PK
        UNIQUEIDENTIFIER PatientId FK
        NVARCHAR IcdCode
        NVARCHAR DiagnosisName
        DATE DiagnosisDate
        BIT IsChronic
        BIT IsResolved
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    Medication {
        UNIQUEIDENTIFIER MedicationId PK
        NVARCHAR MedicationName
        NVARCHAR GenericName
        NVARCHAR NdcCode UK
        NVARCHAR DrugClass
        BIT IsActive
    }

    PatientMedication {
        UNIQUEIDENTIFIER PatientMedicationId PK
        UNIQUEIDENTIFIER PatientId FK
        UNIQUEIDENTIFIER MedicationId FK
        NVARCHAR Dosage
        NVARCHAR Frequency
        DATE StartDate
        DATE EndDate
        BIT IsCurrentlyTaking
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    VitalSign {
        UNIQUEIDENTIFIER VitalSignId PK
        UNIQUEIDENTIFIER PatientId FK
        DATETIME2 RecordedAt
        NVARCHAR RecordedBy
        DECIMAL HeightCm
        DECIMAL WeightKg
        DECIMAL BmiValue
        INT BloodPressureSystolic
        INT HeartRateBpm
        DECIMAL OxygenSaturationPct
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    PatientDocument {
        UNIQUEIDENTIFIER PatientDocumentId PK
        UNIQUEIDENTIFIER PatientId FK
        NVARCHAR DocumentType
        NVARCHAR DocumentName
        NVARCHAR FileUrl
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    Gender ||--o{ Patient : "classifies"
    BloodType ||--o{ Patient : "typed as"
    MaritalStatus ||--o{ Patient : "has status"
    Patient ||--o{ EmergencyContact : "has"
    Patient ||--o{ PatientInsurance : "covered by"
    InsuranceProvider ||--o{ PatientInsurance : "provides"
    Patient ||--o{ PatientAllergy : "has"
    AllergyType ||--o{ PatientAllergy : "typed as"
    AllergySeverity ||--o{ PatientAllergy : "rated"
    Patient ||--o{ MedicalHistory : "has"
    Patient ||--o{ PatientMedication : "takes"
    Medication ||--o{ PatientMedication : "prescribed as"
    Patient ||--o{ VitalSign : "recorded for"
    Patient ||--o{ PatientDocument : "has"
```


---

## 3. DoctorDB — Doctor / Provider Management

```mermaid
erDiagram
    Specialty {
        UNIQUEIDENTIFIER SpecialtyId PK
        NVARCHAR SpecialtyCode UK
        NVARCHAR SpecialtyName
        BIT IsActive
    }

    Department {
        UNIQUEIDENTIFIER DepartmentId PK
        NVARCHAR DepartmentCode UK
        NVARCHAR DepartmentName
        NVARCHAR Location
        UNIQUEIDENTIFIER HeadDoctorId FK
        BIT IsActive
    }

    QualificationType {
        UNIQUEIDENTIFIER QualificationTypeId PK
        NVARCHAR TypeCode UK
        NVARCHAR TypeName
    }

    LeaveType {
        UNIQUEIDENTIFIER LeaveTypeId PK
        NVARCHAR TypeCode UK
        NVARCHAR TypeName
        BIT IsPaid
    }

    Doctor {
        UNIQUEIDENTIFIER DoctorId PK
        UNIQUEIDENTIFIER UserId UK
        NVARCHAR DoctorNumber UK
        NVARCHAR FirstName
        NVARCHAR LastName
        NVARCHAR Title
        UNIQUEIDENTIFIER DepartmentId FK
        UNIQUEIDENTIFIER PrimarySpecialtyId FK
        NVARCHAR LicenseNumber UK
        DATE LicenseExpiryDate
        NVARCHAR NpiNumber UK
        NVARCHAR Email
        DECIMAL ConsultationFee
        DECIMAL FollowUpFee
        BIT IsActive
        BIT IsAcceptingPatients
        DATE JoinDate
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    DoctorSpecialty {
        UNIQUEIDENTIFIER DoctorSpecialtyId PK
        UNIQUEIDENTIFIER DoctorId FK
        UNIQUEIDENTIFIER SpecialtyId FK
        BIT IsPrimary
        DATE CertifiedDate
    }

    DoctorQualification {
        UNIQUEIDENTIFIER DoctorQualificationId PK
        UNIQUEIDENTIFIER DoctorId FK
        UNIQUEIDENTIFIER QualificationTypeId FK
        NVARCHAR QualificationName
        NVARCHAR IssuingInstitution
        DATE AwardedDate
        DATE ExpiryDate
        BIT IsVerified
    }

    WorkSchedule {
        UNIQUEIDENTIFIER WorkScheduleId PK
        UNIQUEIDENTIFIER DoctorId FK
        NVARCHAR ScheduleName
        DATE EffectiveFrom
        DATE EffectiveTo
        BIT IsActive
    }

    WorkScheduleDay {
        UNIQUEIDENTIFIER WorkScheduleDayId PK
        UNIQUEIDENTIFIER WorkScheduleId FK
        TINYINT DayOfWeek
        TIME StartTime
        TIME EndTime
        INT SlotDurationMinutes
        INT MaxAppointmentsPerSlot
        BIT IsActive
    }

    AvailabilitySlot {
        UNIQUEIDENTIFIER AvailabilitySlotId PK
        UNIQUEIDENTIFIER DoctorId FK
        UNIQUEIDENTIFIER WorkScheduleId FK
        DATE SlotDate
        TIME StartTime
        TIME EndTime
        INT MaxCapacity
        INT BookedCount
        NVARCHAR SlotStatus
    }

    DoctorLeave {
        UNIQUEIDENTIFIER DoctorLeaveId PK
        UNIQUEIDENTIFIER DoctorId FK
        UNIQUEIDENTIFIER LeaveTypeId FK
        DATE StartDate
        DATE EndDate
        NVARCHAR Status
        NVARCHAR ApprovedBy
    }

    DoctorRating {
        UNIQUEIDENTIFIER DoctorRatingId PK
        UNIQUEIDENTIFIER DoctorId FK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER AppointmentId UK
        TINYINT Rating
        NVARCHAR ReviewText
        BIT IsPublished
    }

    Department ||--o{ Doctor : "employs"
    Specialty ||--o{ Doctor : "primary specialty"
    Doctor ||--o{ DoctorSpecialty : "holds"
    Specialty ||--o{ DoctorSpecialty : "assigned"
    Doctor ||--o{ DoctorQualification : "earned"
    QualificationType ||--o{ DoctorQualification : "typed"
    Doctor ||--o{ WorkSchedule : "follows"
    WorkSchedule ||--o{ WorkScheduleDay : "defines"
    Doctor ||--o{ AvailabilitySlot : "available"
    WorkSchedule ||--o{ AvailabilitySlot : "generated from"
    Doctor ||--o{ DoctorLeave : "takes"
    LeaveType ||--o{ DoctorLeave : "categorizes"
    Doctor ||--o{ DoctorRating : "receives"
    Doctor ||--o| Department : "heads"
```


---

## 4. AppointmentDB — Appointment Scheduling

```mermaid
erDiagram
    AppointmentType {
        UNIQUEIDENTIFIER AppointmentTypeId PK
        NVARCHAR TypeCode UK
        NVARCHAR TypeName
        INT DefaultDurationMinutes
        BIT IsTelemedicine
        BIT RequiresPreAuth
        BIT IsActive
    }

    AppointmentStatus {
        UNIQUEIDENTIFIER AppointmentStatusId PK
        NVARCHAR StatusCode UK
        NVARCHAR StatusName
        BIT IsFinalState
        INT SortOrder
    }

    CancellationReason {
        UNIQUEIDENTIFIER CancellationReasonId PK
        NVARCHAR ReasonCode UK
        NVARCHAR ReasonName
        NVARCHAR CancelledBy
    }

    RecurrencePattern {
        UNIQUEIDENTIFIER RecurrencePatternId PK
        NVARCHAR PatternCode UK
        NVARCHAR PatternName
        INT IntervalDays
    }

    Appointment {
        UNIQUEIDENTIFIER AppointmentId PK
        NVARCHAR AppointmentNumber UK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER DoctorId
        UNIQUEIDENTIFIER AvailabilitySlotId
        UNIQUEIDENTIFIER AppointmentTypeId FK
        UNIQUEIDENTIFIER AppointmentStatusId FK
        DATE AppointmentDate
        TIME StartTime
        TIME EndTime
        INT DurationMinutes
        NVARCHAR ChiefComplaint
        NVARCHAR RoomNumber
        BIT IsTelemedicine
        BIT IsRecurring
        UNIQUEIDENTIFIER RecurrencePatternId FK
        UNIQUEIDENTIFIER ParentAppointmentId FK
        NVARCHAR BookedBy
        DATETIME2 BookedAt
        BIT IsDeleted
        ROWVERSION RowVersion
    }

    AppointmentStatusHistory {
        UNIQUEIDENTIFIER AppointmentStatusHistoryId PK
        UNIQUEIDENTIFIER AppointmentId FK
        UNIQUEIDENTIFIER FromStatusId FK
        UNIQUEIDENTIFIER ToStatusId FK
        DATETIME2 ChangedAt
        NVARCHAR ChangedBy
        NVARCHAR Reason
    }

    AppointmentCancellation {
        UNIQUEIDENTIFIER AppointmentCancellationId PK
        UNIQUEIDENTIFIER AppointmentId FK
        UNIQUEIDENTIFIER CancellationReasonId FK
        DATETIME2 CancelledAt
        NVARCHAR CancelledBy
        NVARCHAR CancelledByRole
        DECIMAL HoursBeforeAppointment
        BIT LateCancelFeeApplied
    }

    AppointmentReschedule {
        UNIQUEIDENTIFIER AppointmentRescheduleId PK
        UNIQUEIDENTIFIER AppointmentId FK
        DATE OriginalDate
        TIME OriginalStartTime
        DATE NewDate
        TIME NewStartTime
        NVARCHAR RescheduledBy
    }

    AppointmentCheckIn {
        UNIQUEIDENTIFIER AppointmentCheckInId PK
        UNIQUEIDENTIFIER AppointmentId FK
        DATETIME2 CheckedInAt
        NVARCHAR ArrivalStatus
        INT MinutesLate
        INT QueueNumber
    }

    WaitingList {
        UNIQUEIDENTIFIER WaitingListId PK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER DoctorId
        UNIQUEIDENTIFIER AppointmentTypeId FK
        DATE RequestedDateFrom
        DATE RequestedDateTo
        INT Priority
        NVARCHAR Status
    }

    ClinicalNote {
        UNIQUEIDENTIFIER ClinicalNoteId PK
        UNIQUEIDENTIFIER AppointmentId FK
        UNIQUEIDENTIFIER DoctorId
        UNIQUEIDENTIFIER PatientId
        NVARCHAR Subjective
        NVARCHAR Objective
        NVARCHAR Assessment
        NVARCHAR Plan
        BIT FollowUpRequired
        BIT IsSigned
        UNIQUEIDENTIFIER ParentNoteId FK
    }

    Prescription {
        UNIQUEIDENTIFIER PrescriptionId PK
        UNIQUEIDENTIFIER AppointmentId FK
        UNIQUEIDENTIFIER ClinicalNoteId FK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER DoctorId
        NVARCHAR MedicationName
        NVARCHAR Dosage
        NVARCHAR Frequency
        INT DurationDays
        INT Refills
        NVARCHAR Status
    }

    AppointmentDocument {
        UNIQUEIDENTIFIER AppointmentDocumentId PK
        UNIQUEIDENTIFIER AppointmentId FK
        NVARCHAR DocumentType
        NVARCHAR DocumentName
        NVARCHAR FileUrl
    }

    AppointmentType ||--o{ Appointment : "typed"
    AppointmentStatus ||--o{ Appointment : "in state"
    RecurrencePattern ||--o{ Appointment : "repeats"
    Appointment ||--o{ Appointment : "parent of"
    Appointment ||--o{ AppointmentStatusHistory : "tracks"
    AppointmentStatus ||--o{ AppointmentStatusHistory : "from"
    AppointmentStatus ||--o{ AppointmentStatusHistory : "to"
    Appointment ||--o| AppointmentCancellation : "cancelled"
    CancellationReason ||--o{ AppointmentCancellation : "reason"
    Appointment ||--o{ AppointmentReschedule : "rescheduled"
    Appointment ||--o| AppointmentCheckIn : "checked in"
    AppointmentType ||--o{ WaitingList : "requested for"
    Appointment ||--o{ ClinicalNote : "documented"
    ClinicalNote ||--o{ ClinicalNote : "addendum of"
    Appointment ||--o{ Prescription : "prescribed during"
    ClinicalNote ||--o{ Prescription : "linked to"
    Appointment ||--o{ AppointmentDocument : "has"
```


---

## 5. BillingDB — Billing & Payments

```mermaid
erDiagram
    ServiceCode {
        UNIQUEIDENTIFIER ServiceCodeId PK
        NVARCHAR Code UK
        NVARCHAR CodeType
        NVARCHAR Description
        NVARCHAR Category
        DECIMAL UnitPrice
        BIT IsActive
    }

    TaxRate {
        UNIQUEIDENTIFIER TaxRateId PK
        NVARCHAR TaxCode UK
        NVARCHAR TaxName
        DECIMAL Rate
        NVARCHAR Jurisdiction
        DATE EffectiveFrom
        DATE EffectiveTo
        BIT IsActive
    }

    PaymentMethod {
        UNIQUEIDENTIFIER PaymentMethodId PK
        NVARCHAR MethodCode UK
        NVARCHAR MethodName
        BIT IsElectronic
        BIT IsActive
    }

    InsuranceClaim {
        UNIQUEIDENTIFIER InsuranceClaimId PK
        NVARCHAR ClaimNumber UK
        UNIQUEIDENTIFIER PatientId
        NVARCHAR InsuranceProviderCode
        NVARCHAR PolicyNumber
        UNIQUEIDENTIFIER AppointmentId
        UNIQUEIDENTIFIER InvoiceId FK
        DATE ClaimDate
        DECIMAL TotalBilledAmount
        DECIMAL AllowedAmount
        DECIMAL InsurancePaidAmount
        DECIMAL PatientResponsibility
        NVARCHAR Status
    }

    Invoice {
        UNIQUEIDENTIFIER InvoiceId PK
        NVARCHAR InvoiceNumber UK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER DoctorId
        UNIQUEIDENTIFIER AppointmentId UK
        UNIQUEIDENTIFIER InsuranceClaimId FK
        DATE InvoiceDate
        DATE DueDate
        DECIMAL SubTotal
        DECIMAL DiscountAmount
        DECIMAL TaxAmount
        DECIMAL TotalAmount
        DECIMAL InsuranceCoveredAmount
        DECIMAL PatientDueAmount
        DECIMAL PaidAmount
        DECIMAL OutstandingAmount
        NVARCHAR Status
    }

    InvoiceLineItem {
        UNIQUEIDENTIFIER InvoiceLineItemId PK
        UNIQUEIDENTIFIER InvoiceId FK
        UNIQUEIDENTIFIER ServiceCodeId FK
        NVARCHAR Description
        DECIMAL Quantity
        DECIMAL UnitPrice
        DECIMAL DiscountPercent
        UNIQUEIDENTIFIER TaxRateId FK
        DECIMAL TaxAmount
        DECIMAL LineTotal
    }

    Payment {
        UNIQUEIDENTIFIER PaymentId PK
        NVARCHAR PaymentNumber UK
        UNIQUEIDENTIFIER InvoiceId FK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER PaymentMethodId FK
        DATETIME2 PaymentDate
        DECIMAL Amount
        NVARCHAR PayerType
        NVARCHAR Status
        NVARCHAR TransactionReference
    }

    Refund {
        UNIQUEIDENTIFIER RefundId PK
        NVARCHAR RefundNumber UK
        UNIQUEIDENTIFIER PaymentId FK
        UNIQUEIDENTIFIER InvoiceId FK
        DECIMAL Amount
        NVARCHAR Reason
        NVARCHAR Status
        DATETIME2 ProcessedAt
    }

    PaymentPlan {
        UNIQUEIDENTIFIER PaymentPlanId PK
        NVARCHAR PlanNumber UK
        UNIQUEIDENTIFIER PatientId
        UNIQUEIDENTIFIER InvoiceId FK
        DECIMAL TotalAmount
        INT InstallmentCount
        DECIMAL InstallmentAmount
        DATE StartDate
        DATE EndDate
        NVARCHAR Status
    }

    InsuranceClaimLineItem {
        UNIQUEIDENTIFIER InsuranceClaimLineItemId PK
        UNIQUEIDENTIFIER InsuranceClaimId FK
        UNIQUEIDENTIFIER InvoiceLineItemId FK
        DECIMAL BilledAmount
        DECIMAL AllowedAmount
        DECIMAL PaidAmount
        NVARCHAR Status
    }

    Invoice ||--o{ InvoiceLineItem : "contains"
    ServiceCode ||--o{ InvoiceLineItem : "priced by"
    TaxRate ||--o{ InvoiceLineItem : "taxed at"
    Invoice ||--o{ Payment : "paid via"
    PaymentMethod ||--o{ Payment : "using"
    Payment ||--o{ Refund : "refunded"
    Invoice ||--o{ Refund : "refund for"
    Invoice ||--o| PaymentPlan : "installments"
    Invoice ||--o| InsuranceClaim : "claimed"
    InsuranceClaim ||--o| Invoice : "covers"
    InsuranceClaim ||--o{ InsuranceClaimLineItem : "line detail"
    InvoiceLineItem ||--o{ InsuranceClaimLineItem : "adjudicated"
```

---

## 6. NotificationDB — Notification Management

```mermaid
erDiagram
    NotificationChannel {
        UNIQUEIDENTIFIER NotificationChannelId PK
        NVARCHAR ChannelCode UK
        NVARCHAR ChannelName
        BIT IsActive
    }

    NotificationEventType {
        UNIQUEIDENTIFIER NotificationEventTypeId PK
        NVARCHAR EventCode UK
        NVARCHAR EventName
        NVARCHAR DefaultChannels
        BIT IsActive
    }

    NotificationTemplate {
        UNIQUEIDENTIFIER NotificationTemplateId PK
        UNIQUEIDENTIFIER NotificationEventTypeId FK
        UNIQUEIDENTIFIER NotificationChannelId FK
        NVARCHAR LanguageCode
        NVARCHAR TemplateName
        NVARCHAR SubjectTemplate
        NVARCHAR BodyTemplate
        BIT IsActive
        INT Version
    }

    Notification {
        UNIQUEIDENTIFIER NotificationId PK
        NVARCHAR NotificationNumber UK
        UNIQUEIDENTIFIER RecipientUserId
        NVARCHAR RecipientEmail
        NVARCHAR RecipientPhone
        UNIQUEIDENTIFIER NotificationEventTypeId FK
        UNIQUEIDENTIFIER NotificationChannelId FK
        UNIQUEIDENTIFIER NotificationTemplateId FK
        NVARCHAR Subject
        NVARCHAR Body
        NVARCHAR RelatedEntityType
        UNIQUEIDENTIFIER RelatedEntityId
        DATETIME2 ScheduledAt
        DATETIME2 SentAt
        TINYINT Priority
        NVARCHAR Status
        INT RetryCount
    }

    NotificationDeliveryLog {
        UNIQUEIDENTIFIER NotificationDeliveryLogId PK
        UNIQUEIDENTIFIER NotificationId FK
        INT AttemptNumber
        DATETIME2 AttemptedAt
        DATETIME2 DeliveredAt
        NVARCHAR Outcome
        NVARCHAR GatewayMessageId
        NVARCHAR ErrorMessage
    }

    UserNotificationPreference {
        UNIQUEIDENTIFIER UserNotificationPreferenceId PK
        UNIQUEIDENTIFIER UserId
        UNIQUEIDENTIFIER NotificationChannelId FK
        UNIQUEIDENTIFIER NotificationEventTypeId FK
        BIT IsEnabled
        TIME QuietHoursStart
        TIME QuietHoursEnd
    }

    NotificationOptOut {
        UNIQUEIDENTIFIER NotificationOptOutId PK
        UNIQUEIDENTIFIER UserId
        UNIQUEIDENTIFIER NotificationChannelId FK
        DATETIME2 OptedOutAt
        BIT IsActive
    }

    InAppNotification {
        UNIQUEIDENTIFIER InAppNotificationId PK
        UNIQUEIDENTIFIER NotificationId FK
        UNIQUEIDENTIFIER RecipientUserId
        NVARCHAR Title
        NVARCHAR Message
        NVARCHAR ActionUrl
        BIT IsRead
        DATETIME2 ReadAt
    }

    NotificationEventType ||--o{ NotificationTemplate : "templated by"
    NotificationChannel ||--o{ NotificationTemplate : "for channel"
    NotificationEventType ||--o{ Notification : "triggered by"
    NotificationChannel ||--o{ Notification : "sent via"
    NotificationTemplate ||--o{ Notification : "rendered from"
    Notification ||--o{ NotificationDeliveryLog : "delivered"
    Notification ||--o| InAppNotification : "displayed as"
    NotificationChannel ||--o{ UserNotificationPreference : "preference for"
    NotificationEventType ||--o{ UserNotificationPreference : "event preference"
    NotificationChannel ||--o{ NotificationOptOut : "opted out of"
```


---

## 7. AuditDB — Audit Logging

```mermaid
erDiagram
    AuditService {
        UNIQUEIDENTIFIER AuditServiceId PK
        NVARCHAR ServiceCode UK
        NVARCHAR ServiceName
        BIT IsActive
    }

    AuditAction {
        UNIQUEIDENTIFIER AuditActionId PK
        NVARCHAR ActionCode UK
        NVARCHAR ActionName
        NVARCHAR Category
    }

    AuditLog {
        UNIQUEIDENTIFIER AuditLogId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        UNIQUEIDENTIFIER AuditActionId FK
        NVARCHAR EntityName
        NVARCHAR EntityId
        NVARCHAR UserId
        NVARCHAR Username
        NVARCHAR UserRole
        NVARCHAR IpAddress
        NVARCHAR CorrelationId
        NVARCHAR OldValues
        NVARCHAR NewValues
        NVARCHAR ChangedFields
        DATETIME2 Timestamp
        BIT IsSuccessful
    }

    SecurityEvent {
        UNIQUEIDENTIFIER SecurityEventId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        NVARCHAR EventType
        NVARCHAR UserId
        NVARCHAR Username
        NVARCHAR IpAddress
        NVARCHAR UserAgent
        NVARCHAR GeoLocation
        BIT IsSuccessful
        NVARCHAR FailureReason
        TINYINT RiskScore
        DATETIME2 Timestamp
    }

    DataAccessLog {
        UNIQUEIDENTIFIER DataAccessLogId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        NVARCHAR UserId
        NVARCHAR Username
        NVARCHAR PatientId
        NVARCHAR ResourceType
        NVARCHAR AccessPurpose
        DATETIME2 AccessedAt
        BIT WasEmergencyAccess
    }

    ApiAccessLog {
        UNIQUEIDENTIFIER ApiAccessLogId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        NVARCHAR HttpMethod
        NVARCHAR Endpoint
        NVARCHAR UserId
        NVARCHAR IpAddress
        DATETIME2 RequestedAt
        INT DurationMs
        INT HttpStatusCode
        BIT IsSuccessful
    }

    DataExportLog {
        UNIQUEIDENTIFIER DataExportLogId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        NVARCHAR UserId
        NVARCHAR ExportType
        NVARCHAR Format
        INT RecordCount
        DATETIME2 ExportedAt
    }

    SystemHealthLog {
        UNIQUEIDENTIFIER SystemHealthLogId PK
        UNIQUEIDENTIFIER AuditServiceId FK
        NVARCHAR EventType
        NVARCHAR Severity
        NVARCHAR Message
        NVARCHAR HostName
        DATETIME2 Timestamp
        INT DurationMs
    }

    AuditService ||--o{ AuditLog : "produces"
    AuditAction ||--o{ AuditLog : "classifies"
    AuditService ||--o{ SecurityEvent : "reports"
    AuditService ||--o{ DataAccessLog : "tracks"
    AuditService ||--o{ ApiAccessLog : "logs"
    AuditService ||--o{ DataExportLog : "records"
    AuditService ||--o{ SystemHealthLog : "monitors"
```

---

## 8. Cross-Service Relationship Map (Application Layer)

> **Note:** These relationships are maintained by the application layer (no cross-DB foreign keys). This diagram shows the logical links between microservice boundaries.

```mermaid
erDiagram
    AuthDB_User {
        UNIQUEIDENTIFIER UserId PK
    }
    PatientDB_Patient {
        UNIQUEIDENTIFIER PatientId PK
        UNIQUEIDENTIFIER UserId "links to AuthDB"
    }
    DoctorDB_Doctor {
        UNIQUEIDENTIFIER DoctorId PK
        UNIQUEIDENTIFIER UserId "links to AuthDB"
    }
    AppointmentDB_Appointment {
        UNIQUEIDENTIFIER AppointmentId PK
        UNIQUEIDENTIFIER PatientId "links to PatientDB"
        UNIQUEIDENTIFIER DoctorId "links to DoctorDB"
        UNIQUEIDENTIFIER AvailabilitySlotId "links to DoctorDB"
    }
    BillingDB_Invoice {
        UNIQUEIDENTIFIER InvoiceId PK
        UNIQUEIDENTIFIER PatientId "links to PatientDB"
        UNIQUEIDENTIFIER DoctorId "links to DoctorDB"
        UNIQUEIDENTIFIER AppointmentId "links to AppointmentDB"
    }
    NotificationDB_Notification {
        UNIQUEIDENTIFIER NotificationId PK
        UNIQUEIDENTIFIER RecipientUserId "links to AuthDB"
        UNIQUEIDENTIFIER RelatedEntityId "links to any"
    }
    AuditDB_AuditLog {
        UNIQUEIDENTIFIER AuditLogId PK
        NVARCHAR UserId "links to AuthDB"
        NVARCHAR EntityId "links to any"
    }

    AuthDB_User ||--o| PatientDB_Patient : "identity"
    AuthDB_User ||--o| DoctorDB_Doctor : "identity"
    PatientDB_Patient ||--o{ AppointmentDB_Appointment : "books"
    DoctorDB_Doctor ||--o{ AppointmentDB_Appointment : "provides"
    AppointmentDB_Appointment ||--o| BillingDB_Invoice : "billed"
    AuthDB_User ||--o{ NotificationDB_Notification : "receives"
    AuthDB_User ||--o{ AuditDB_AuditLog : "audited"
```
