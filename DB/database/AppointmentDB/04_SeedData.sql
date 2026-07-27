-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Appointment Scheduling
-- Database:     AppointmentDB
-- Script:       04_SeedData.sql
-- Description:  Seeds all lookup tables (appointment types,
--               statuses, cancellation reasons, recurrence
--               patterns) and inserts sample appointments
--               covering multiple lifecycle states.
-- ============================================================

USE [AppointmentDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: AppointmentType
-- ============================================================
INSERT INTO [dbo].[AppointmentType]
    ([TypeCode], [TypeName], [Description], [DefaultDurationMinutes], [IsTelemedicine], [RequiresPreAuth], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (N'NEW_PATIENT',  N'New Patient Consultation', N'First visit for a new patient',             60, 0, 0, 1, N'system', N'system'),
    (N'FOLLOW_UP',    N'Follow-Up Visit',          N'Scheduled follow-up for ongoing condition', 30, 0, 0, 1, N'system', N'system'),
    (N'ANNUAL_PHYS',  N'Annual Physical',          N'Yearly preventive health examination',      60, 0, 0, 1, N'system', N'system'),
    (N'URGENT',       N'Urgent Care Visit',        N'Same-day or next-day urgent appointment',   30, 0, 0, 1, N'system', N'system'),
    (N'PROCEDURE',    N'Procedure',                N'In-office clinical procedure',              45, 0, 1, 1, N'system', N'system'),
    (N'TELE_CONSULT', N'Telemedicine Consultation',N'Video or phone consultation',               30, 1, 0, 1, N'system', N'system'),
    (N'LAB_REVIEW',   N'Lab Results Review',       N'Appointment to review diagnostic results',  20, 0, 0, 1, N'system', N'system'),
    (N'PRE_OP',       N'Pre-Operative Assessment', N'Pre-surgery evaluation',                    45, 0, 1, 1, N'system', N'system'),
    (N'POST_OP',      N'Post-Operative Follow-Up', N'Post-surgery recovery check',               30, 0, 0, 1, N'system', N'system'),
    (N'VACCINATION',  N'Vaccination',              N'Immunization appointment',                  15, 0, 0, 1, N'system', N'system'),
    (N'COUNSELING',   N'Counseling Session',       N'Mental health or nutritional counseling',   60, 0, 0, 1, N'system', N'system'),
    (N'EMERGENCY',    N'Emergency Consultation',   N'Unscheduled emergency visit',               30, 0, 0, 1, N'system', N'system');
GO

-- ============================================================
-- SEED: AppointmentStatus  (lifecycle order)
-- ============================================================
INSERT INTO [dbo].[AppointmentStatus]
    ([StatusCode], [StatusName], [Description], [IsFinalState], [SortOrder], [CreatedBy], [UpdatedBy])
VALUES
    (N'PENDING',      N'Pending',              N'Booked but not yet confirmed',              0,  1, N'system', N'system'),
    (N'CONFIRMED',    N'Confirmed',            N'Confirmed by patient or staff',             0,  2, N'system', N'system'),
    (N'REMINDED',     N'Reminder Sent',        N'Reminder notification dispatched',          0,  3, N'system', N'system'),
    (N'CHECKED_IN',   N'Checked In',           N'Patient has arrived and checked in',        0,  4, N'system', N'system'),
    (N'IN_PROGRESS',  N'In Progress',          N'Patient is currently with the doctor',      0,  5, N'system', N'system'),
    (N'COMPLETED',    N'Completed',            N'Appointment concluded successfully',        1,  6, N'system', N'system'),
    (N'NO_SHOW',      N'No Show',              N'Patient did not attend',                    1,  7, N'system', N'system'),
    (N'CANCELLED',    N'Cancelled',            N'Appointment was cancelled',                 1,  8, N'system', N'system'),
    (N'RESCHEDULED',  N'Rescheduled',          N'Appointment moved to a new slot',           0,  9, N'system', N'system'),
    (N'ON_HOLD',      N'On Hold',              N'Temporarily held pending confirmation',     0, 10, N'system', N'system');
GO

-- ============================================================
-- SEED: CancellationReason
-- ============================================================
INSERT INTO [dbo].[CancellationReason]
    ([ReasonCode], [ReasonName], [CancelledBy], [CreatedBy], [UpdatedBy])
VALUES
    (N'PAT_SCHEDULE',  N'Patient scheduling conflict',                N'Patient', N'system', N'system'),
    (N'PAT_NOSHOW',    N'Patient no-show',                            N'System',  N'system', N'system'),
    (N'PAT_FEELING',   N'Patient feeling better',                     N'Patient', N'system', N'system'),
    (N'PAT_TRANSPORT', N'Patient transportation issue',               N'Patient', N'system', N'system'),
    (N'PAT_OTHER',     N'Patient - other reason',                     N'Patient', N'system', N'system'),
    (N'DOC_LEAVE',     N'Doctor on leave',                            N'Doctor',  N'system', N'system'),
    (N'DOC_EMERGENCY', N'Doctor has emergency',                       N'Doctor',  N'system', N'system'),
    (N'DOC_OTHER',     N'Doctor - other reason',                      N'Doctor',  N'system', N'system'),
    (N'SYS_OVERBOOK',  N'System overbooking correction',              N'System',  N'system', N'system'),
    (N'SYS_MAINT',     N'System maintenance window',                  N'System',  N'system', N'system'),
    (N'ADMIN_POLICY',  N'Administrative policy change',               N'Admin',   N'system', N'system'),
    (N'ADMIN_OPER',    N'Administrative operational issue',           N'Admin',   N'system', N'system');
GO

-- ============================================================
-- SEED: RecurrencePattern
-- ============================================================
INSERT INTO [dbo].[RecurrencePattern]
    ([PatternCode], [PatternName], [IntervalDays], [Description], [CreatedBy], [UpdatedBy])
VALUES
    (N'WEEKLY',      N'Weekly',      7,   N'Repeat every 7 days',  N'system', N'system'),
    (N'BIWEEKLY',    N'Biweekly',    14,  N'Repeat every 14 days', N'system', N'system'),
    (N'MONTHLY',     N'Monthly',     30,  N'Repeat every 30 days', N'system', N'system'),
    (N'BIMONTHLY',   N'Bimonthly',   60,  N'Repeat every 60 days', N'system', N'system'),
    (N'QUARTERLY',   N'Quarterly',   90,  N'Repeat every 90 days', N'system', N'system'),
    (N'SEMIANNUAL',  N'Semi-Annual', 180, N'Repeat every 6 months',N'system', N'system'),
    (N'ANNUAL',      N'Annual',      365, N'Repeat every year',    N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Appointments
-- Note: PatientId / DoctorId are illustrative GUIDs.
--       In production these come from PatientDB / DoctorDB
--       via application-layer lookups.
-- ============================================================
DECLARE @TypeNewPatient UNIQUEIDENTIFIER = (SELECT [AppointmentTypeId] FROM [dbo].[AppointmentType] WHERE [TypeCode] = N'NEW_PATIENT');
DECLARE @TypeFollowUp   UNIQUEIDENTIFIER = (SELECT [AppointmentTypeId] FROM [dbo].[AppointmentType] WHERE [TypeCode] = N'FOLLOW_UP');
DECLARE @TypeUrgent     UNIQUEIDENTIFIER = (SELECT [AppointmentTypeId] FROM [dbo].[AppointmentType] WHERE [TypeCode] = N'URGENT');
DECLARE @TypeTele       UNIQUEIDENTIFIER = (SELECT [AppointmentTypeId] FROM [dbo].[AppointmentType] WHERE [TypeCode] = N'TELE_CONSULT');

DECLARE @StatusPending   UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'PENDING');
DECLARE @StatusConfirmed UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'CONFIRMED');
DECLARE @StatusCompleted UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'COMPLETED');
DECLARE @StatusCancelled UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'CANCELLED');
DECLARE @StatusCheckedIn UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'CHECKED_IN');

-- Placeholder IDs matching PatientDB / DoctorDB seed data (app-layer resolved)
DECLARE @PatientA   UNIQUEIDENTIFIER = NEWID();
DECLARE @PatientB   UNIQUEIDENTIFIER = NEWID();
DECLARE @DoctorA    UNIQUEIDENTIFIER = NEWID();
DECLARE @DoctorB    UNIQUEIDENTIFIER = NEWID();

DECLARE @Apt1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Apt2Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Apt3Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Apt4Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Apt5Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[Appointment]
    ([AppointmentId], [AppointmentNumber], [PatientId], [DoctorId],
     [AppointmentTypeId], [AppointmentStatusId],
     [AppointmentDate], [StartTime], [EndTime], [DurationMinutes],
     [ChiefComplaint], [RoomNumber], [IsTelemedicine], [TelemedicineUrl], [BookedBy], [BookedAt],
     [ConfirmedAt], [CreatedBy], [UpdatedBy])
VALUES
    -- Completed appointment
    (@Apt1Id, N'APT-000001', @PatientA, @DoctorA,
     @TypeNewPatient, @StatusCompleted,
     N'2026-07-15', N'09:00', N'10:00', 60,
     N'Chest pain and shortness of breath on exertion',
     N'Room 301', 0, NULL, N'receptionist1', N'2026-07-10 14:00:00',
     N'2026-07-11 09:00:00', N'system', N'system'),

    -- Confirmed upcoming appointment
    (@Apt2Id, N'APT-000002', @PatientB, @DoctorA,
     @TypeFollowUp, @StatusConfirmed,
     N'2026-08-04', N'09:30', N'10:00', 30,
     N'Follow-up for hypertension management',
     N'Room 301', 0, NULL, N'receptionist1', N'2026-07-20 10:00:00',
     N'2026-07-20 15:00:00', N'system', N'system'),

    -- Checked-in today
    (@Apt3Id, N'APT-000003', @PatientA, @DoctorB,
     @TypeUrgent, @StatusCheckedIn,
     N'2026-07-26', N'10:00', N'10:30', 30,
     N'Sudden severe headache',
     N'Room 204', 0, NULL, N'receptionist1', N'2026-07-26 09:45:00',
     N'2026-07-26 09:45:00', N'system', N'system'),

    -- Telemedicine - pending
    (@Apt4Id, N'APT-000004', @PatientB, @DoctorB,
     @TypeTele, @StatusPending,
     N'2026-08-10', N'14:00', N'14:30', 30,
     N'Medication review and refill request',
     NULL, 1, N'https://telehealth.healthcare.com/session/APT-000004', N'patient', N'2026-07-25 11:00:00',
     NULL, N'system', N'system'),

    -- Cancelled appointment
    (@Apt5Id, N'APT-000005', @PatientA, @DoctorA,
     @TypeFollowUp, @StatusCancelled,
     N'2026-07-22', N'11:00', N'11:30', 30,
     N'Routine follow-up',
     N'Room 301', 0, NULL, N'receptionist1', N'2026-07-15 16:00:00',
     NULL, N'system', N'system');
GO

-- ============================================================
-- SEED: Status History for completed appointment
-- ============================================================
DECLARE @Apt1 UNIQUEIDENTIFIER = (SELECT [AppointmentId] FROM [dbo].[Appointment] WHERE [AppointmentNumber] = N'APT-000001');
DECLARE @SPending   UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'PENDING');
DECLARE @SConfirmed UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'CONFIRMED');
DECLARE @SCheckedIn UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'CHECKED_IN');
DECLARE @SInProg    UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'IN_PROGRESS');
DECLARE @SCompleted UNIQUEIDENTIFIER = (SELECT [AppointmentStatusId] FROM [dbo].[AppointmentStatus] WHERE [StatusCode] = N'COMPLETED');

INSERT INTO [dbo].[AppointmentStatusHistory]
    ([AppointmentId], [FromStatusId], [ToStatusId], [ChangedAt], [ChangedBy], [Reason], [CreatedBy], [UpdatedBy])
VALUES
    (@Apt1, NULL,        @SPending,   N'2026-07-10 14:00:00', N'receptionist1', N'Initial booking',       N'system', N'system'),
    (@Apt1, @SPending,   @SConfirmed, N'2026-07-11 09:00:00', N'patient',       N'Patient confirmed via SMS', N'system', N'system'),
    (@Apt1, @SConfirmed, @SCheckedIn, N'2026-07-15 08:55:00', N'receptionist1', N'Patient arrived early',  N'system', N'system'),
    (@Apt1, @SCheckedIn, @SInProg,    N'2026-07-15 09:05:00', N'dr.smith',      N'Doctor started consultation', N'system', N'system'),
    (@Apt1, @SInProg,    @SCompleted, N'2026-07-15 09:58:00', N'dr.smith',      N'Consultation completed', N'system', N'system');
GO

-- ============================================================
-- SEED: Check-In record for appointment 3
-- ============================================================
DECLARE @Apt3 UNIQUEIDENTIFIER = (SELECT [AppointmentId] FROM [dbo].[Appointment] WHERE [AppointmentNumber] = N'APT-000003');

INSERT INTO [dbo].[AppointmentCheckIn]
    ([AppointmentId], [CheckedInAt], [CheckedInBy], [ArrivalStatus], [MinutesLate], [QueueNumber], [CreatedBy], [UpdatedBy])
VALUES
    (@Apt3, N'2026-07-26 09:52:00', N'receptionist1', N'Early', NULL, 3, N'system', N'system');
GO

-- ============================================================
-- SEED: Cancellation record for appointment 5
-- ============================================================
DECLARE @Apt5     UNIQUEIDENTIFIER = (SELECT [AppointmentId] FROM [dbo].[Appointment] WHERE [AppointmentNumber] = N'APT-000005');
DECLARE @CReason  UNIQUEIDENTIFIER = (SELECT [CancellationReasonId] FROM [dbo].[CancellationReason] WHERE [ReasonCode] = N'PAT_SCHEDULE');

INSERT INTO [dbo].[AppointmentCancellation]
    ([AppointmentId], [CancellationReasonId], [CancelledAt], [CancelledBy], [CancelledByRole],
     [HoursBeforeAppointment], [LateCancelFeeApplied], [Notes], [CreatedBy], [UpdatedBy])
VALUES
    (@Apt5, @CReason, N'2026-07-21 08:00:00', N'john.doe', N'Patient',
     27.0, 0, N'Patient called to reschedule due to work conflict', N'system', N'system');
GO

-- ============================================================
-- SEED: Clinical Note for completed appointment
-- ============================================================
DECLARE @Apt1N UNIQUEIDENTIFIER = (SELECT [AppointmentId] FROM [dbo].[Appointment] WHERE [AppointmentNumber] = N'APT-000001');
DECLARE @NoteId UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[ClinicalNote]
    ([ClinicalNoteId], [AppointmentId], [DoctorId], [PatientId], [NoteDate],
     [Subjective], [Objective], [Assessment], [Plan],
     [FollowUpRequired], [FollowUpInDays], [IsSigned], [SignedAt], [SignedBy],
     [CreatedBy], [UpdatedBy])
SELECT
    @NoteId,
    [AppointmentId],
    [DoctorId],
    [PatientId],
    N'2026-07-15 09:58:00',
    N'Patient reports chest tightness and shortness of breath on moderate exertion for the past 3 weeks. No chest pain at rest. No palpitations. No syncope.',
    N'BP 138/88 mmHg. HR 76 bpm regular. SpO2 98% on room air. Lungs clear. Heart sounds normal, no murmurs. ECG: normal sinus rhythm.',
    N'Stable angina pectoris, likely effort-induced. Rule out CAD. Underlying hypertension noted.',
    N'1. Order stress ECG and lipid panel. 2. Start Amlodipine 5mg daily. 3. Lifestyle modification counseling. 4. Follow-up in 4 weeks.',
    1, 28, 1, N'2026-07-15 10:05:00', N'dr.smith', N'system', N'system'
FROM [dbo].[Appointment]
WHERE [AppointmentNumber] = N'APT-000001';
GO

-- ============================================================
-- SEED: Prescription for completed appointment
-- ============================================================
DECLARE @AptP UNIQUEIDENTIFIER = (SELECT [AppointmentId] FROM [dbo].[Appointment] WHERE [AppointmentNumber] = N'APT-000001');
DECLARE @NoteP UNIQUEIDENTIFIER = (SELECT [ClinicalNoteId] FROM [dbo].[ClinicalNote] WHERE [AppointmentId] = @AptP);

INSERT INTO [dbo].[Prescription]
    ([AppointmentId], [ClinicalNoteId], [PatientId], [DoctorId], [PrescriptionDate],
     [MedicationName], [GenericName], [Dosage], [Frequency], [Route],
     [DurationDays], [Quantity], [Refills], [Instructions], [IsControlledSubstance], [Status],
     [CreatedBy], [UpdatedBy])
SELECT
    a.[AppointmentId], @NoteP, a.[PatientId], a.[DoctorId],
    N'2026-07-15 10:00:00',
    N'Amlodipine 5mg', N'Amlodipine',
    N'5mg', N'Once daily', N'Oral',
    90, 90, 2,
    N'Take one tablet daily in the morning. Monitor for ankle swelling.',
    0, N'Active', N'system', N'system'
FROM [dbo].[Appointment] a
WHERE a.[AppointmentNumber] = N'APT-000001';
GO

-- ============================================================
-- SEED: Waiting List entry
-- ============================================================
INSERT INTO [dbo].[WaitingList]
    ([PatientId], [DoctorId], [AppointmentTypeId],
     [RequestedDateFrom], [RequestedDateTo],
     [PreferredTimeFrom], [PreferredTimeTo],
     [Priority], [Status], [Notes], [CreatedBy], [UpdatedBy])
SELECT
    NEWID(), NEWID(),
    (SELECT [AppointmentTypeId] FROM [dbo].[AppointmentType] WHERE [TypeCode] = N'URGENT'),
    N'2026-08-01', N'2026-08-15',
    N'09:00', N'12:00',
    2, N'Waiting',
    N'Patient has worsening chest symptoms, needs urgent cardiology review',
    N'system', N'system';
GO

PRINT 'AppointmentDB seed data inserted successfully.';
GO
