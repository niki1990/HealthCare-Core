-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Appointment Scheduling
-- Database:     AppointmentDB
-- Script:       02_CreateTables.sql
-- Description:  All appointment domain tables normalized to 3NF.
--               Covers appointment types, statuses, the core
--               appointment record, check-in, cancellations,
--               reschedules, waiting list, recurrence patterns,
--               and clinical encounter notes.
-- ============================================================

USE [AppointmentDB];
GO

-- ============================================================
-- TABLE: AppointmentType  (Lookup)
-- Why: Classifies appointment purpose — New Patient, Follow-Up,
--      Annual Physical, Procedure, Telemedicine, etc. Drives
--      duration defaults, billing codes, and routing logic.
-- ============================================================
CREATE TABLE [dbo].[AppointmentType]
(
    [AppointmentTypeId]      UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppointmentType_Id] DEFAULT (NEWSEQUENTIALID()),
    [TypeCode]               NVARCHAR(30)     NOT NULL,
    [TypeName]               NVARCHAR(100)    NOT NULL,
    [Description]            NVARCHAR(500)    NULL,
    [DefaultDurationMinutes] INT              NOT NULL CONSTRAINT [DF_AppointmentType_Duration] DEFAULT (30),
    [IsTelemedicine]         BIT              NOT NULL CONSTRAINT [DF_AppointmentType_IsTele] DEFAULT (0),
    [RequiresPreAuth]        BIT              NOT NULL CONSTRAINT [DF_AppointmentType_PreAuth] DEFAULT (0),
    [IsActive]               BIT              NOT NULL CONSTRAINT [DF_AppointmentType_IsActive] DEFAULT (1),
    [CreatedDate]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]              NVARCHAR(256)    NOT NULL,
    [UpdatedDate]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]              NVARCHAR(256)    NOT NULL,
    [IsDeleted]              BIT              NOT NULL CONSTRAINT [DF_AppointmentType_IsDeleted] DEFAULT (0),
    [RowVersion]             ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentType] PRIMARY KEY CLUSTERED ([AppointmentTypeId] ASC),
    CONSTRAINT [UQ_AppointmentType_TypeCode] UNIQUE NONCLUSTERED ([TypeCode]),
    CONSTRAINT [CK_AppointmentType_Duration] CHECK ([DefaultDurationMinutes] IN (10,15,20,30,45,60,90,120))
);
GO

-- ============================================================
-- TABLE: AppointmentStatus  (Lookup)
-- Why: Centralizes the full status lifecycle so that all
--      services use consistent state labels. Transitions are
--      enforced at the application layer.
-- ============================================================
CREATE TABLE [dbo].[AppointmentStatus]
(
    [AppointmentStatusId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppointmentStatus_Id] DEFAULT (NEWSEQUENTIALID()),
    [StatusCode]          NVARCHAR(30)     NOT NULL,
    [StatusName]          NVARCHAR(100)    NOT NULL,
    [Description]         NVARCHAR(500)    NULL,
    [IsFinalState]        BIT              NOT NULL CONSTRAINT [DF_AppointmentStatus_IsFinal] DEFAULT (0),
    [SortOrder]           INT              NOT NULL CONSTRAINT [DF_AppointmentStatus_SortOrder] DEFAULT (0),
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentStatus_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentStatus_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_AppointmentStatus_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentStatus] PRIMARY KEY CLUSTERED ([AppointmentStatusId] ASC),
    CONSTRAINT [UQ_AppointmentStatus_StatusCode] UNIQUE NONCLUSTERED ([StatusCode])
);
GO

-- ============================================================
-- TABLE: CancellationReason  (Lookup)
-- Why: Standardizes cancellation reason codes for reporting
--      and for calculating no-show/cancellation rates per
--      doctor, department, and time period.
-- ============================================================
CREATE TABLE [dbo].[CancellationReason]
(
    [CancellationReasonId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_CancellationReason_Id] DEFAULT (NEWSEQUENTIALID()),
    [ReasonCode]           NVARCHAR(30)     NOT NULL,
    [ReasonName]           NVARCHAR(200)    NOT NULL,
    [CancelledBy]          NVARCHAR(20)     NOT NULL,  -- 'Patient', 'Doctor', 'System', 'Admin'
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_CancellationReason_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_CancellationReason_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_CancellationReason_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_CancellationReason] PRIMARY KEY CLUSTERED ([CancellationReasonId] ASC),
    CONSTRAINT [UQ_CancellationReason_ReasonCode] UNIQUE NONCLUSTERED ([ReasonCode]),
    CONSTRAINT [CK_CancellationReason_CancelledBy] CHECK ([CancelledBy] IN (N'Patient', N'Doctor', N'System', N'Admin'))
);
GO

-- ============================================================
-- TABLE: RecurrencePattern  (Lookup)
-- Why: Defines recurrence rules for chronic-condition
--      follow-up programs (Weekly, Biweekly, Monthly,
--      Quarterly). Supports auto-scheduling of series.
-- ============================================================
CREATE TABLE [dbo].[RecurrencePattern]
(
    [RecurrencePatternId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_RecurrencePattern_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatternCode]           NVARCHAR(20)     NOT NULL,
    [PatternName]           NVARCHAR(100)    NOT NULL,
    [IntervalDays]          INT              NOT NULL,   -- 7=Weekly, 14=Biweekly, 30=Monthly
    [Description]           NVARCHAR(500)    NULL,
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_RecurrencePattern_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_RecurrencePattern_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_RecurrencePattern_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_RecurrencePattern] PRIMARY KEY CLUSTERED ([RecurrencePatternId] ASC),
    CONSTRAINT [UQ_RecurrencePattern_PatternCode] UNIQUE NONCLUSTERED ([PatternCode]),
    CONSTRAINT [CK_RecurrencePattern_Interval] CHECK ([IntervalDays] > 0)
);
GO

-- ============================================================
-- TABLE: Appointment
-- Why: The central entity of the system. Each row represents
--      a single scheduled encounter between a patient and a
--      doctor. Stores all cross-service reference IDs as plain
--      UNIQUEIDENTIFIERs (no cross-DB FKs). The full lifecycle
--      state is tracked via AppointmentStatusId.
-- ============================================================
CREATE TABLE [dbo].[Appointment]
(
    [AppointmentId]          UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Appointment_AppointmentId] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentNumber]      NVARCHAR(20)     NOT NULL,   -- Human-readable reference: APT-000001
    [PatientId]              UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient (app-layer)
    [DoctorId]               UNIQUEIDENTIFIER NOT NULL,   -- Ref: DoctorDB.Doctor (app-layer)
    [AvailabilitySlotId]     UNIQUEIDENTIFIER NULL,       -- Ref: DoctorDB.AvailabilitySlot (app-layer)
    [AppointmentTypeId]      UNIQUEIDENTIFIER NOT NULL,
    [AppointmentStatusId]    UNIQUEIDENTIFIER NOT NULL,
    [AppointmentDate]        DATE             NOT NULL,
    [StartTime]              TIME(0)          NOT NULL,
    [EndTime]                TIME(0)          NOT NULL,
    [DurationMinutes]        INT              NOT NULL,
    [ChiefComplaint]         NVARCHAR(1000)   NULL,       -- Patient-reported reason for visit
    [SpecialtyId]            UNIQUEIDENTIFIER NULL,       -- Ref: DoctorDB.Specialty (app-layer)
    [RoomNumber]             NVARCHAR(50)     NULL,
    [IsTelemedicine]         BIT              NOT NULL CONSTRAINT [DF_Appointment_IsTelemedicine] DEFAULT (0),
    [TelemedicineUrl]        NVARCHAR(1000)   NULL,
    [IsRecurring]            BIT              NOT NULL CONSTRAINT [DF_Appointment_IsRecurring] DEFAULT (0),
    [RecurrencePatternId]    UNIQUEIDENTIFIER NULL,
    [ParentAppointmentId]    UNIQUEIDENTIFIER NULL,       -- For recurring series: links to first appointment
    [RecurrenceEndDate]      DATE             NULL,
    [BookedBy]               NVARCHAR(256)    NOT NULL,   -- Username of booker
    [BookedAt]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_Appointment_BookedAt] DEFAULT (SYSUTCDATETIME()),
    [ConfirmedAt]            DATETIME2(7)     NULL,
    [ReminderSentAt]         DATETIME2(7)     NULL,
    [PatientNotes]           NVARCHAR(2000)   NULL,
    [InternalNotes]          NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_Appointment_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]              NVARCHAR(256)    NOT NULL,
    [UpdatedDate]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_Appointment_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]              NVARCHAR(256)    NOT NULL,
    [IsDeleted]              BIT              NOT NULL CONSTRAINT [DF_Appointment_IsDeleted] DEFAULT (0),
    [RowVersion]             ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Appointment] PRIMARY KEY CLUSTERED ([AppointmentId] ASC),
    CONSTRAINT [FK_Appointment_AppointmentType] FOREIGN KEY ([AppointmentTypeId]) REFERENCES [dbo].[AppointmentType]([AppointmentTypeId]),
    CONSTRAINT [FK_Appointment_AppointmentStatus] FOREIGN KEY ([AppointmentStatusId]) REFERENCES [dbo].[AppointmentStatus]([AppointmentStatusId]),
    CONSTRAINT [FK_Appointment_RecurrencePattern] FOREIGN KEY ([RecurrencePatternId]) REFERENCES [dbo].[RecurrencePattern]([RecurrencePatternId]),
    CONSTRAINT [FK_Appointment_ParentAppointment] FOREIGN KEY ([ParentAppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [UQ_Appointment_AppointmentNumber] UNIQUE NONCLUSTERED ([AppointmentNumber]),
    CONSTRAINT [CK_Appointment_Times] CHECK ([EndTime] > [StartTime]),
    CONSTRAINT [CK_Appointment_Duration] CHECK ([DurationMinutes] > 0),
    CONSTRAINT [CK_Appointment_TelemedicineUrl] CHECK ([IsTelemedicine] = 0 OR [TelemedicineUrl] IS NOT NULL)
);
GO

-- ============================================================
-- TABLE: AppointmentStatusHistory
-- Why: Immutable audit trail of every status transition for
--      an appointment. Required for SLA compliance reporting,
--      dispute resolution, and clinical audit.
-- ============================================================
CREATE TABLE [dbo].[AppointmentStatusHistory]
(
    [AppointmentStatusHistoryId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppStatusHistory_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]              UNIQUEIDENTIFIER NOT NULL,
    [FromStatusId]               UNIQUEIDENTIFIER NULL,   -- NULL for the initial Pending status
    [ToStatusId]                 UNIQUEIDENTIFIER NOT NULL,
    [ChangedAt]                  DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppStatusHistory_ChangedAt] DEFAULT (SYSUTCDATETIME()),
    [ChangedBy]                  NVARCHAR(256)    NOT NULL,
    [Reason]                     NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]                DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppStatusHistory_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                  NVARCHAR(256)    NOT NULL,
    [UpdatedDate]                DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppStatusHistory_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                  NVARCHAR(256)    NOT NULL,
    [IsDeleted]                  BIT              NOT NULL CONSTRAINT [DF_AppStatusHistory_IsDeleted] DEFAULT (0),
    [RowVersion]                 ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentStatusHistory] PRIMARY KEY CLUSTERED ([AppointmentStatusHistoryId] ASC),
    CONSTRAINT [FK_AppStatusHistory_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [FK_AppStatusHistory_FromStatus] FOREIGN KEY ([FromStatusId]) REFERENCES [dbo].[AppointmentStatus]([AppointmentStatusId]),
    CONSTRAINT [FK_AppStatusHistory_ToStatus] FOREIGN KEY ([ToStatusId]) REFERENCES [dbo].[AppointmentStatus]([AppointmentStatusId])
);
GO

-- ============================================================
-- TABLE: AppointmentCancellation
-- Why: Captures the detailed cancellation record when an
--      appointment moves to Cancelled state. Stored separately
--      to keep the Appointment table lean and to support
--      cancellation policy enforcement (late-cancel fees).
-- ============================================================
CREATE TABLE [dbo].[AppointmentCancellation]
(
    [AppointmentCancellationId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppCancellation_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]             UNIQUEIDENTIFIER NOT NULL,
    [CancellationReasonId]      UNIQUEIDENTIFIER NOT NULL,
    [CancelledAt]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCancellation_CancelledAt] DEFAULT (SYSUTCDATETIME()),
    [CancelledBy]               NVARCHAR(256)    NOT NULL,
    [CancelledByRole]           NVARCHAR(50)     NOT NULL,  -- 'Patient', 'Doctor', 'Admin'
    [HoursBeforeAppointment]    DECIMAL(6,2)     NULL,      -- For late-cancellation fee logic
    [LateCancelFeeApplied]      BIT              NOT NULL CONSTRAINT [DF_AppCancellation_LateFee] DEFAULT (0),
    [Notes]                     NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCancellation_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                 NVARCHAR(256)    NOT NULL,
    [UpdatedDate]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCancellation_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                 NVARCHAR(256)    NOT NULL,
    [IsDeleted]                 BIT              NOT NULL CONSTRAINT [DF_AppCancellation_IsDeleted] DEFAULT (0),
    [RowVersion]                ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentCancellation] PRIMARY KEY CLUSTERED ([AppointmentCancellationId] ASC),
    CONSTRAINT [FK_AppCancellation_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [FK_AppCancellation_CancellationReason] FOREIGN KEY ([CancellationReasonId]) REFERENCES [dbo].[CancellationReason]([CancellationReasonId]),
    CONSTRAINT [UQ_AppCancellation_AppointmentId] UNIQUE NONCLUSTERED ([AppointmentId])  -- One cancellation record per appointment
);
GO

-- ============================================================
-- TABLE: AppointmentReschedule
-- Why: Tracks every reschedule event (original vs new slot).
--      Enables reschedule frequency reporting, identifies
--      problematic scheduling patterns, and maintains audit.
-- ============================================================
CREATE TABLE [dbo].[AppointmentReschedule]
(
    [AppointmentRescheduleId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppReschedule_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]           UNIQUEIDENTIFIER NOT NULL,
    [OriginalDate]            DATE             NOT NULL,
    [OriginalStartTime]       TIME(0)          NOT NULL,
    [NewDate]                 DATE             NOT NULL,
    [NewStartTime]            TIME(0)          NOT NULL,
    [RescheduledBy]           NVARCHAR(256)    NOT NULL,
    [RescheduledByRole]       NVARCHAR(50)     NOT NULL,
    [Reason]                  NVARCHAR(1000)   NULL,
    [RescheduledAt]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppReschedule_RescheduledAt] DEFAULT (SYSUTCDATETIME()),
    -- Standard audit columns
    [CreatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppReschedule_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]               NVARCHAR(256)    NOT NULL,
    [UpdatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppReschedule_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]               NVARCHAR(256)    NOT NULL,
    [IsDeleted]               BIT              NOT NULL CONSTRAINT [DF_AppReschedule_IsDeleted] DEFAULT (0),
    [RowVersion]              ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentReschedule] PRIMARY KEY CLUSTERED ([AppointmentRescheduleId] ASC),
    CONSTRAINT [FK_AppReschedule_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId])
);
GO

-- ============================================================
-- TABLE: AppointmentCheckIn
-- Why: Records patient arrival and check-in details including
--      actual arrival time vs scheduled time, triage info,
--      and queue position. Feeds wait-time analytics.
-- ============================================================
CREATE TABLE [dbo].[AppointmentCheckIn]
(
    [AppointmentCheckInId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppCheckIn_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]        UNIQUEIDENTIFIER NOT NULL,
    [CheckedInAt]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCheckIn_CheckedInAt] DEFAULT (SYSUTCDATETIME()),
    [CheckedInBy]          NVARCHAR(256)    NOT NULL,
    [ArrivalStatus]        NVARCHAR(20)     NOT NULL CONSTRAINT [DF_AppCheckIn_ArrivalStatus] DEFAULT (N'OnTime'),
    -- 'OnTime', 'Early', 'Late', 'NoShow'
    [MinutesLate]          INT              NULL,
    [QueueNumber]          INT              NULL,
    [TriageNotes]          NVARCHAR(1000)   NULL,
    [SeenByDoctorAt]       DATETIME2(7)     NULL,
    [CheckedOutAt]         DATETIME2(7)     NULL,
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCheckIn_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppCheckIn_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_AppCheckIn_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentCheckIn] PRIMARY KEY CLUSTERED ([AppointmentCheckInId] ASC),
    CONSTRAINT [FK_AppCheckIn_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [UQ_AppCheckIn_AppointmentId] UNIQUE NONCLUSTERED ([AppointmentId]),
    CONSTRAINT [CK_AppCheckIn_ArrivalStatus] CHECK ([ArrivalStatus] IN (N'OnTime', N'Early', N'Late', N'NoShow'))
);
GO

-- ============================================================
-- TABLE: WaitingList
-- Why: Manages the queue for appointments when no immediate
--      slot is available. Enables automated notification when
--      a cancellation opens a matching slot.
-- ============================================================
CREATE TABLE [dbo].[WaitingList]
(
    [WaitingListId]       UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_WaitingList_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]           UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [DoctorId]            UNIQUEIDENTIFIER NOT NULL,   -- Ref: DoctorDB.Doctor
    [AppointmentTypeId]   UNIQUEIDENTIFIER NOT NULL,
    [RequestedDateFrom]   DATE             NOT NULL,
    [RequestedDateTo]     DATE             NULL,
    [PreferredTimeFrom]   TIME(0)          NULL,
    [PreferredTimeTo]     TIME(0)          NULL,
    [Priority]            INT              NOT NULL CONSTRAINT [DF_WaitingList_Priority] DEFAULT (5),  -- 1=Urgent, 5=Routine
    [Status]              NVARCHAR(20)     NOT NULL CONSTRAINT [DF_WaitingList_Status] DEFAULT (N'Waiting'),
    -- Status: 'Waiting', 'Offered', 'Accepted', 'Expired', 'Cancelled'
    [OfferedAppointmentId] UNIQUEIDENTIFIER NULL,      -- Ref: Appointment if slot offered
    [OfferedAt]           DATETIME2(7)     NULL,
    [ExpiresAt]           DATETIME2(7)     NULL,
    [Notes]               NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_WaitingList_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_WaitingList_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_WaitingList_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_WaitingList] PRIMARY KEY CLUSTERED ([WaitingListId] ASC),
    CONSTRAINT [FK_WaitingList_AppointmentType] FOREIGN KEY ([AppointmentTypeId]) REFERENCES [dbo].[AppointmentType]([AppointmentTypeId]),
    CONSTRAINT [CK_WaitingList_Status] CHECK ([Status] IN (N'Waiting', N'Offered', N'Accepted', N'Expired', N'Cancelled')),
    CONSTRAINT [CK_WaitingList_Priority] CHECK ([Priority] BETWEEN 1 AND 10),
    CONSTRAINT [CK_WaitingList_DateRange] CHECK ([RequestedDateTo] IS NULL OR [RequestedDateTo] >= [RequestedDateFrom])
);
GO

-- ============================================================
-- TABLE: ClinicalNote
-- Why: Stores the doctor's SOAP-structured encounter notes
--      from each appointment (Subjective, Objective,
--      Assessment, Plan). Separated from Appointment to allow
--      multi-part notes, addendums, and future versioning.
-- ============================================================
CREATE TABLE [dbo].[ClinicalNote]
(
    [ClinicalNoteId]    UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_ClinicalNote_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]     UNIQUEIDENTIFIER NOT NULL,
    [DoctorId]          UNIQUEIDENTIFIER NOT NULL,   -- Ref: DoctorDB.Doctor
    [PatientId]         UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [NoteDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_ClinicalNote_NoteDate] DEFAULT (SYSUTCDATETIME()),
    [Subjective]        NVARCHAR(MAX)    NULL,        -- Patient's reported symptoms
    [Objective]         NVARCHAR(MAX)    NULL,        -- Clinician's observations and measurements
    [Assessment]        NVARCHAR(MAX)    NULL,        -- Diagnosis and clinical assessment
    [Plan]              NVARCHAR(MAX)    NULL,        -- Treatment plan and next steps
    [FollowUpRequired]  BIT              NOT NULL CONSTRAINT [DF_ClinicalNote_FollowUp] DEFAULT (0),
    [FollowUpInDays]    INT              NULL,
    [IsSigned]          BIT              NOT NULL CONSTRAINT [DF_ClinicalNote_IsSigned] DEFAULT (0),
    [SignedAt]          DATETIME2(7)     NULL,
    [SignedBy]          NVARCHAR(256)    NULL,
    [IsAddendum]        BIT              NOT NULL CONSTRAINT [DF_ClinicalNote_IsAddendum] DEFAULT (0),
    [ParentNoteId]      UNIQUEIDENTIFIER NULL,        -- Links addendum to original note
    -- Standard audit columns
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_ClinicalNote_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_ClinicalNote_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_ClinicalNote_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_ClinicalNote] PRIMARY KEY CLUSTERED ([ClinicalNoteId] ASC),
    CONSTRAINT [FK_ClinicalNote_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [FK_ClinicalNote_ParentNote] FOREIGN KEY ([ParentNoteId]) REFERENCES [dbo].[ClinicalNote]([ClinicalNoteId]),
    CONSTRAINT [CK_ClinicalNote_FollowUpDays] CHECK ([FollowUpInDays] IS NULL OR [FollowUpInDays] > 0),
    CONSTRAINT [CK_ClinicalNote_SignedConsistency] CHECK ([IsSigned] = 0 OR ([SignedAt] IS NOT NULL AND [SignedBy] IS NOT NULL))
);
GO

-- ============================================================
-- TABLE: Prescription
-- Why: Stores medication prescriptions issued during an
--      appointment. Each prescription line is a separate row
--      enabling structured drug-interaction checks and
--      pharmacy integration via RxNorm/NDC codes.
-- ============================================================
CREATE TABLE [dbo].[Prescription]
(
    [PrescriptionId]     UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Prescription_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]      UNIQUEIDENTIFIER NOT NULL,
    [ClinicalNoteId]     UNIQUEIDENTIFIER NULL,
    [PatientId]          UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [DoctorId]           UNIQUEIDENTIFIER NOT NULL,   -- Ref: DoctorDB.Doctor
    [PrescriptionDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_Prescription_PrescriptionDate] DEFAULT (SYSUTCDATETIME()),
    [MedicationName]     NVARCHAR(300)    NOT NULL,
    [GenericName]        NVARCHAR(300)    NULL,
    [NdcCode]            NVARCHAR(20)     NULL,
    [Dosage]             NVARCHAR(100)    NOT NULL,
    [Frequency]          NVARCHAR(100)    NOT NULL,
    [Route]              NVARCHAR(50)     NULL,
    [DurationDays]       INT              NULL,
    [Quantity]           DECIMAL(8,2)     NULL,
    [Refills]            INT              NOT NULL CONSTRAINT [DF_Prescription_Refills] DEFAULT (0),
    [Instructions]       NVARCHAR(2000)   NULL,
    [IsControlledSubstance] BIT           NOT NULL CONSTRAINT [DF_Prescription_IsControlled] DEFAULT (0),
    [Status]             NVARCHAR(20)     NOT NULL CONSTRAINT [DF_Prescription_Status] DEFAULT (N'Active'),
    -- Status: 'Active', 'Filled', 'Cancelled', 'Expired'
    -- Standard audit columns
    [CreatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_Prescription_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(256)    NOT NULL,
    [UpdatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_Prescription_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]          NVARCHAR(256)    NOT NULL,
    [IsDeleted]          BIT              NOT NULL CONSTRAINT [DF_Prescription_IsDeleted] DEFAULT (0),
    [RowVersion]         ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Prescription] PRIMARY KEY CLUSTERED ([PrescriptionId] ASC),
    CONSTRAINT [FK_Prescription_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId]),
    CONSTRAINT [FK_Prescription_ClinicalNote] FOREIGN KEY ([ClinicalNoteId]) REFERENCES [dbo].[ClinicalNote]([ClinicalNoteId]),
    CONSTRAINT [CK_Prescription_Status] CHECK ([Status] IN (N'Active', N'Filled', N'Cancelled', N'Expired')),
    CONSTRAINT [CK_Prescription_Refills] CHECK ([Refills] >= 0)
);
GO

-- ============================================================
-- TABLE: AppointmentDocument
-- Why: Links supporting documents (referral letters, lab
--      requisitions, imaging orders) to a specific appointment.
--      Metadata only — actual files live in blob storage.
-- ============================================================
CREATE TABLE [dbo].[AppointmentDocument]
(
    [AppointmentDocumentId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AppointmentDocument_Id] DEFAULT (NEWSEQUENTIALID()),
    [AppointmentId]         UNIQUEIDENTIFIER NOT NULL,
    [DocumentType]          NVARCHAR(100)    NOT NULL,   -- 'Referral', 'LabOrder', 'ImagingOrder'
    [DocumentName]          NVARCHAR(300)    NOT NULL,
    [FileUrl]               NVARCHAR(1000)   NOT NULL,
    [FileSizeBytes]         BIGINT           NULL,
    [MimeType]              NVARCHAR(100)    NULL,
    [UploadedAt]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentDocument_UploadedAt] DEFAULT (SYSUTCDATETIME()),
    [UploadedBy]            NVARCHAR(256)    NOT NULL,
    -- Standard audit columns
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentDocument_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_AppointmentDocument_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_AppointmentDocument_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AppointmentDocument] PRIMARY KEY CLUSTERED ([AppointmentDocumentId] ASC),
    CONSTRAINT [FK_AppointmentDocument_Appointment] FOREIGN KEY ([AppointmentId]) REFERENCES [dbo].[Appointment]([AppointmentId])
);
GO

PRINT 'AppointmentDB tables created successfully.';
GO
