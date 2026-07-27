-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Doctor / Provider Management
-- Database:     DoctorDB
-- Script:       02_CreateTables.sql
-- Description:  All doctor/provider domain tables normalized
--               to 3NF. Covers specialty lookups, doctor
--               profiles, qualifications, schedules,
--               availability slots, and leave records.
-- ============================================================

USE [DoctorDB];
GO

-- ============================================================
-- TABLE: Specialty  (Lookup)
-- Why: Normalizes medical specialties to enable doctor
--      search by specialty and appointment routing logic.
-- ============================================================
CREATE TABLE [dbo].[Specialty]
(
    [SpecialtyId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Specialty_SpecialtyId] DEFAULT (NEWSEQUENTIALID()),
    [SpecialtyCode] NVARCHAR(20)     NOT NULL,
    [SpecialtyName] NVARCHAR(200)    NOT NULL,
    [Description]   NVARCHAR(1000)   NULL,
    [IsActive]      BIT              NOT NULL CONSTRAINT [DF_Specialty_IsActive] DEFAULT (1),
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_Specialty_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_Specialty_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_Specialty_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Specialty] PRIMARY KEY CLUSTERED ([SpecialtyId] ASC),
    CONSTRAINT [UQ_Specialty_SpecialtyCode] UNIQUE NONCLUSTERED ([SpecialtyCode])
);
GO

-- ============================================================
-- TABLE: Department  (Lookup)
-- Why: Represents hospital departments (Cardiology, Neurology,
--      Pediatrics). Doctors belong to departments; used for
--      routing, reporting, and room assignment.
-- ============================================================
CREATE TABLE [dbo].[Department]
(
    [DepartmentId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Department_DepartmentId] DEFAULT (NEWSEQUENTIALID()),
    [DepartmentCode] NVARCHAR(20)     NOT NULL,
    [DepartmentName] NVARCHAR(200)    NOT NULL,
    [Location]       NVARCHAR(200)    NULL,   -- Building / floor / wing
    [ContactPhone]   NVARCHAR(20)     NULL,
    [ContactEmail]   NVARCHAR(320)    NULL,
    [HeadDoctorId]   UNIQUEIDENTIFIER NULL,   -- Self-reference resolved after Doctor table insert
    [IsActive]       BIT              NOT NULL CONSTRAINT [DF_Department_IsActive] DEFAULT (1),
    [CreatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_Department_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]      NVARCHAR(256)    NOT NULL,
    [UpdatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_Department_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]      NVARCHAR(256)    NOT NULL,
    [IsDeleted]      BIT              NOT NULL CONSTRAINT [DF_Department_IsDeleted] DEFAULT (0),
    [RowVersion]     ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Department] PRIMARY KEY CLUSTERED ([DepartmentId] ASC),
    CONSTRAINT [UQ_Department_DepartmentCode] UNIQUE NONCLUSTERED ([DepartmentCode])
);
GO

-- ============================================================
-- TABLE: QualificationType  (Lookup)
-- Why: Standardizes credential categories (Medical Degree,
--      Board Certification, Fellowship, License) to enable
--      structured credential verification workflows.
-- ============================================================
CREATE TABLE [dbo].[QualificationType]
(
    [QualificationTypeId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_QualificationType_Id] DEFAULT (NEWSEQUENTIALID()),
    [TypeCode]              NVARCHAR(20)     NOT NULL,
    [TypeName]              NVARCHAR(100)    NOT NULL,
    [Description]           NVARCHAR(500)    NULL,
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_QualificationType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_QualificationType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_QualificationType_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_QualificationType] PRIMARY KEY CLUSTERED ([QualificationTypeId] ASC),
    CONSTRAINT [UQ_QualificationType_TypeCode] UNIQUE NONCLUSTERED ([TypeCode])
);
GO

-- ============================================================
-- TABLE: LeaveType  (Lookup)
-- Why: Classifies leave categories (Annual, Sick, Emergency,
--      Conference) enabling schedule impact analysis and
--      automated coverage assignment.
-- ============================================================
CREATE TABLE [dbo].[LeaveType]
(
    [LeaveTypeId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_LeaveType_Id] DEFAULT (NEWSEQUENTIALID()),
    [TypeCode]      NVARCHAR(20)     NOT NULL,
    [TypeName]      NVARCHAR(100)    NOT NULL,
    [IsPaid]        BIT              NOT NULL CONSTRAINT [DF_LeaveType_IsPaid] DEFAULT (1),
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_LeaveType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_LeaveType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_LeaveType_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_LeaveType] PRIMARY KEY CLUSTERED ([LeaveTypeId] ASC),
    CONSTRAINT [UQ_LeaveType_TypeCode] UNIQUE NONCLUSTERED ([TypeCode])
);
GO

-- ============================================================
-- TABLE: Doctor
-- Why: Core record for every registered physician/provider.
--      UserId links to AuthDB for login identity. Stores
--      professional profile, contact, and licensing details.
--      No cross-DB FK — link managed at application layer.
-- ============================================================
CREATE TABLE [dbo].[Doctor]
(
    [DoctorId]             UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Doctor_DoctorId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]               UNIQUEIDENTIFIER NOT NULL,   -- Reference to AuthDB.User (app-layer only)
    [DoctorNumber]         NVARCHAR(20)     NOT NULL,   -- Internal staff ID / Provider ID
    [FirstName]            NVARCHAR(100)    NOT NULL,
    [MiddleName]           NVARCHAR(100)    NULL,
    [LastName]             NVARCHAR(100)    NOT NULL,
    [Title]                NVARCHAR(50)     NULL,       -- 'Dr.', 'Prof.'
    [Suffix]               NVARCHAR(50)     NULL,       -- 'MD', 'DO', 'PhD'
    [DepartmentId]         UNIQUEIDENTIFIER NOT NULL,
    [PrimarySpecialtyId]   UNIQUEIDENTIFIER NOT NULL,
    [LicenseNumber]        NVARCHAR(100)    NOT NULL,
    [LicenseState]         NVARCHAR(100)    NULL,
    [LicenseExpiryDate]    DATE             NOT NULL,
    [NpiNumber]            NVARCHAR(20)     NULL,       -- National Provider Identifier
    [DeaNumber]            NVARCHAR(20)     NULL,       -- Drug Enforcement Administration number
    [DateOfBirth]          DATE             NULL,
    [GenderCode]           NVARCHAR(10)     NULL,       -- Denormalized copy for profile display
    [PrimaryPhone]         NVARCHAR(20)     NOT NULL,
    [SecondaryPhone]       NVARCHAR(20)     NULL,
    [Email]                NVARCHAR(320)    NOT NULL,
    [Biography]            NVARCHAR(MAX)    NULL,
    [ProfilePhotoUrl]      NVARCHAR(1000)   NULL,
    [YearsOfExperience]    INT              NULL,
    [ConsultationFee]      DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Doctor_ConsultationFee] DEFAULT (0),
    [FollowUpFee]          DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Doctor_FollowUpFee] DEFAULT (0),
    [IsActive]             BIT              NOT NULL CONSTRAINT [DF_Doctor_IsActive] DEFAULT (1),
    [IsAcceptingPatients]  BIT              NOT NULL CONSTRAINT [DF_Doctor_IsAcceptingPatients] DEFAULT (1),
    [JoinDate]             DATE             NOT NULL CONSTRAINT [DF_Doctor_JoinDate] DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_Doctor_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_Doctor_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_Doctor_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Doctor] PRIMARY KEY CLUSTERED ([DoctorId] ASC),
    CONSTRAINT [FK_Doctor_Department] FOREIGN KEY ([DepartmentId]) REFERENCES [dbo].[Department]([DepartmentId]),
    CONSTRAINT [FK_Doctor_PrimarySpecialty] FOREIGN KEY ([PrimarySpecialtyId]) REFERENCES [dbo].[Specialty]([SpecialtyId]),
    CONSTRAINT [UQ_Doctor_DoctorNumber] UNIQUE NONCLUSTERED ([DoctorNumber]),
    CONSTRAINT [UQ_Doctor_UserId] UNIQUE NONCLUSTERED ([UserId]),
    CONSTRAINT [UQ_Doctor_LicenseNumber] UNIQUE NONCLUSTERED ([LicenseNumber]),
    CONSTRAINT [CK_Doctor_ConsultationFee] CHECK ([ConsultationFee] >= 0),
    CONSTRAINT [CK_Doctor_FollowUpFee] CHECK ([FollowUpFee] >= 0),
    CONSTRAINT [CK_Doctor_YearsOfExperience] CHECK ([YearsOfExperience] IS NULL OR [YearsOfExperience] >= 0)
);
GO

-- Add filtered unique index for NpiNumber (WHERE not valid inline)
CREATE UNIQUE NONCLUSTERED INDEX [UQ_Doctor_NpiNumber]
    ON [dbo].[Doctor] ([NpiNumber])
    WHERE [NpiNumber] IS NOT NULL;
GO

-- Add FK from Department.HeadDoctorId -> Doctor.DoctorId after Doctor table exists
ALTER TABLE [dbo].[Department]
    ADD CONSTRAINT [FK_Department_HeadDoctor]
    FOREIGN KEY ([HeadDoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]);
GO

-- ============================================================
-- TABLE: DoctorSpecialty
-- Why: A doctor may hold multiple specialties (e.g., Internal
--      Medicine + Cardiology). This junction table captures
--      all specialties beyond the primary one.
-- ============================================================
CREATE TABLE [dbo].[DoctorSpecialty]
(
    [DoctorSpecialtyId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DoctorSpecialty_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]          UNIQUEIDENTIFIER NOT NULL,
    [SpecialtyId]       UNIQUEIDENTIFIER NOT NULL,
    [IsPrimary]         BIT              NOT NULL CONSTRAINT [DF_DoctorSpecialty_IsPrimary] DEFAULT (0),
    [CertifiedDate]     DATE             NULL,
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorSpecialty_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorSpecialty_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_DoctorSpecialty_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_DoctorSpecialty] PRIMARY KEY CLUSTERED ([DoctorSpecialtyId] ASC),
    CONSTRAINT [FK_DoctorSpecialty_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [FK_DoctorSpecialty_Specialty] FOREIGN KEY ([SpecialtyId]) REFERENCES [dbo].[Specialty]([SpecialtyId]),
    CONSTRAINT [UQ_DoctorSpecialty_DoctorSpecialty] UNIQUE NONCLUSTERED ([DoctorId], [SpecialtyId])
);
GO

-- ============================================================
-- TABLE: DoctorQualification
-- Why: Stores all academic degrees, certifications, and
--      board credentials for each doctor. Required for
--      credentialing, insurance panel enrollment, and
--      regulatory compliance.
-- ============================================================
CREATE TABLE [dbo].[DoctorQualification]
(
    [DoctorQualificationId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DoctorQualification_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]              UNIQUEIDENTIFIER NOT NULL,
    [QualificationTypeId]   UNIQUEIDENTIFIER NOT NULL,
    [QualificationName]     NVARCHAR(300)    NOT NULL,   -- e.g., 'MD - Harvard Medical School'
    [IssuingInstitution]    NVARCHAR(300)    NOT NULL,
    [IssuingCountry]        NVARCHAR(100)    NULL,
    [AwardedDate]           DATE             NOT NULL,
    [ExpiryDate]            DATE             NULL,
    [CertificateNumber]     NVARCHAR(100)    NULL,
    [DocumentUrl]           NVARCHAR(1000)   NULL,       -- Blob storage reference
    [IsVerified]            BIT              NOT NULL CONSTRAINT [DF_DoctorQualification_IsVerified] DEFAULT (0),
    [VerifiedDate]          DATETIME2(7)     NULL,
    [VerifiedBy]            NVARCHAR(256)    NULL,
    -- Standard audit columns
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorQualification_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorQualification_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_DoctorQualification_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_DoctorQualification] PRIMARY KEY CLUSTERED ([DoctorQualificationId] ASC),
    CONSTRAINT [FK_DoctorQualification_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [FK_DoctorQualification_QualificationType] FOREIGN KEY ([QualificationTypeId]) REFERENCES [dbo].[QualificationType]([QualificationTypeId]),
    CONSTRAINT [CK_DoctorQualification_Dates] CHECK ([ExpiryDate] IS NULL OR [ExpiryDate] >= [AwardedDate])
);
GO

-- ============================================================
-- TABLE: WorkSchedule
-- Why: Defines a doctor's recurring weekly work pattern.
--      A doctor may have multiple named schedules (e.g.,
--      "Morning Clinic", "Afternoon Surgery") that drive
--      available slot generation.
-- ============================================================
CREATE TABLE [dbo].[WorkSchedule]
(
    [WorkScheduleId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_WorkSchedule_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]        UNIQUEIDENTIFIER NOT NULL,
    [ScheduleName]    NVARCHAR(200)    NOT NULL,   -- 'Morning Clinic', 'Evening OPD'
    [EffectiveFrom]   DATE             NOT NULL,
    [EffectiveTo]     DATE             NULL,       -- NULL = indefinitely active
    [IsActive]        BIT              NOT NULL CONSTRAINT [DF_WorkSchedule_IsActive] DEFAULT (1),
    [Notes]           NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_WorkSchedule_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(256)    NOT NULL,
    [UpdatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_WorkSchedule_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]       NVARCHAR(256)    NOT NULL,
    [IsDeleted]       BIT              NOT NULL CONSTRAINT [DF_WorkSchedule_IsDeleted] DEFAULT (0),
    [RowVersion]      ROWVERSION       NOT NULL,

    CONSTRAINT [PK_WorkSchedule] PRIMARY KEY CLUSTERED ([WorkScheduleId] ASC),
    CONSTRAINT [FK_WorkSchedule_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [CK_WorkSchedule_Dates] CHECK ([EffectiveTo] IS NULL OR [EffectiveTo] >= [EffectiveFrom])
);
GO

-- ============================================================
-- TABLE: WorkScheduleDay
-- Why: Stores per-day-of-week time blocks within a schedule.
--      Separating this from WorkSchedule allows different
--      hours on different days without schema duplication.
-- ============================================================
CREATE TABLE [dbo].[WorkScheduleDay]
(
    [WorkScheduleDayId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_WorkScheduleDay_Id] DEFAULT (NEWSEQUENTIALID()),
    [WorkScheduleId]     UNIQUEIDENTIFIER NOT NULL,
    [DayOfWeek]          TINYINT          NOT NULL,   -- 1=Monday ... 7=Sunday (ISO 8601)
    [StartTime]          TIME(0)          NOT NULL,   -- e.g., 08:00
    [EndTime]            TIME(0)          NOT NULL,   -- e.g., 16:00
    [SlotDurationMinutes] INT             NOT NULL CONSTRAINT [DF_WorkScheduleDay_SlotDuration] DEFAULT (30),
    [MaxAppointmentsPerSlot] INT          NOT NULL CONSTRAINT [DF_WorkScheduleDay_MaxSlot] DEFAULT (1),
    [IsActive]           BIT              NOT NULL CONSTRAINT [DF_WorkScheduleDay_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_WorkScheduleDay_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(256)    NOT NULL,
    [UpdatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_WorkScheduleDay_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]          NVARCHAR(256)    NOT NULL,
    [IsDeleted]          BIT              NOT NULL CONSTRAINT [DF_WorkScheduleDay_IsDeleted] DEFAULT (0),
    [RowVersion]         ROWVERSION       NOT NULL,

    CONSTRAINT [PK_WorkScheduleDay] PRIMARY KEY CLUSTERED ([WorkScheduleDayId] ASC),
    CONSTRAINT [FK_WorkScheduleDay_WorkSchedule] FOREIGN KEY ([WorkScheduleId]) REFERENCES [dbo].[WorkSchedule]([WorkScheduleId]),
    CONSTRAINT [CK_WorkScheduleDay_DayOfWeek] CHECK ([DayOfWeek] BETWEEN 1 AND 7),
    CONSTRAINT [CK_WorkScheduleDay_Times] CHECK ([EndTime] > [StartTime]),
    CONSTRAINT [CK_WorkScheduleDay_SlotDuration] CHECK ([SlotDurationMinutes] IN (10, 15, 20, 30, 45, 60)),
    CONSTRAINT [CK_WorkScheduleDay_MaxSlot] CHECK ([MaxAppointmentsPerSlot] >= 1),
    CONSTRAINT [UQ_WorkScheduleDay_ScheduleDay] UNIQUE NONCLUSTERED ([WorkScheduleId], [DayOfWeek])
);
GO

-- ============================================================
-- TABLE: AvailabilitySlot
-- Why: Pre-generated concrete time slots for a specific date.
--      Generated from WorkScheduleDay patterns by a background
--      job. Enables fast appointment booking without on-the-fly
--      schedule calculation.
-- ============================================================
CREATE TABLE [dbo].[AvailabilitySlot]
(
    [AvailabilitySlotId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AvailabilitySlot_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]           UNIQUEIDENTIFIER NOT NULL,
    [WorkScheduleId]     UNIQUEIDENTIFIER NOT NULL,
    [SlotDate]           DATE             NOT NULL,
    [StartTime]          TIME(0)          NOT NULL,
    [EndTime]            TIME(0)          NOT NULL,
    [MaxCapacity]        INT              NOT NULL CONSTRAINT [DF_AvailabilitySlot_MaxCapacity] DEFAULT (1),
    [BookedCount]        INT              NOT NULL CONSTRAINT [DF_AvailabilitySlot_BookedCount] DEFAULT (0),
    [SlotStatus]         NVARCHAR(20)     NOT NULL CONSTRAINT [DF_AvailabilitySlot_SlotStatus] DEFAULT (N'Available'),
    -- SlotStatus: 'Available', 'Booked', 'Blocked', 'Cancelled'
    -- Standard audit columns
    [CreatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_AvailabilitySlot_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(256)    NOT NULL,
    [UpdatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_AvailabilitySlot_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]          NVARCHAR(256)    NOT NULL,
    [IsDeleted]          BIT              NOT NULL CONSTRAINT [DF_AvailabilitySlot_IsDeleted] DEFAULT (0),
    [RowVersion]         ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AvailabilitySlot] PRIMARY KEY CLUSTERED ([AvailabilitySlotId] ASC),
    CONSTRAINT [FK_AvailabilitySlot_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [FK_AvailabilitySlot_WorkSchedule] FOREIGN KEY ([WorkScheduleId]) REFERENCES [dbo].[WorkSchedule]([WorkScheduleId]),
    CONSTRAINT [CK_AvailabilitySlot_Times] CHECK ([EndTime] > [StartTime]),
    CONSTRAINT [CK_AvailabilitySlot_BookedCount] CHECK ([BookedCount] >= 0 AND [BookedCount] <= [MaxCapacity]),
    CONSTRAINT [CK_AvailabilitySlot_Status] CHECK ([SlotStatus] IN (N'Available', N'Booked', N'Blocked', N'Cancelled')),
    CONSTRAINT [UQ_AvailabilitySlot_DoctorDateStart] UNIQUE NONCLUSTERED ([DoctorId], [SlotDate], [StartTime])
);
GO

-- ============================================================
-- TABLE: DoctorLeave
-- Why: Records approved leave periods for a doctor. Used by
--      the scheduling engine to block slot generation and
--      notify patients with existing appointments.
-- ============================================================
CREATE TABLE [dbo].[DoctorLeave]
(
    [DoctorLeaveId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DoctorLeave_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]      UNIQUEIDENTIFIER NOT NULL,
    [LeaveTypeId]   UNIQUEIDENTIFIER NOT NULL,
    [StartDate]     DATE             NOT NULL,
    [EndDate]       DATE             NOT NULL,
    [Reason]        NVARCHAR(1000)   NULL,
    [Status]        NVARCHAR(20)     NOT NULL CONSTRAINT [DF_DoctorLeave_Status] DEFAULT (N'Pending'),
    -- Status: 'Pending', 'Approved', 'Rejected', 'Cancelled'
    [ApprovedBy]    NVARCHAR(256)    NULL,
    [ApprovedDate]  DATETIME2(7)     NULL,
    [Notes]         NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorLeave_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorLeave_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_DoctorLeave_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_DoctorLeave] PRIMARY KEY CLUSTERED ([DoctorLeaveId] ASC),
    CONSTRAINT [FK_DoctorLeave_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [FK_DoctorLeave_LeaveType] FOREIGN KEY ([LeaveTypeId]) REFERENCES [dbo].[LeaveType]([LeaveTypeId]),
    CONSTRAINT [CK_DoctorLeave_Dates] CHECK ([EndDate] >= [StartDate]),
    CONSTRAINT [CK_DoctorLeave_Status] CHECK ([Status] IN (N'Pending', N'Approved', N'Rejected', N'Cancelled'))
);
GO

-- ============================================================
-- TABLE: DoctorRating
-- Why: Captures post-appointment patient ratings and reviews
--      for quality monitoring, public profiles, and
--      performance management.
-- ============================================================
CREATE TABLE [dbo].[DoctorRating]
(
    [DoctorRatingId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DoctorRating_Id] DEFAULT (NEWSEQUENTIALID()),
    [DoctorId]        UNIQUEIDENTIFIER NOT NULL,
    [PatientId]       UNIQUEIDENTIFIER NOT NULL,   -- Reference to PatientDB.Patient (app-layer)
    [AppointmentId]   UNIQUEIDENTIFIER NOT NULL,   -- Reference to AppointmentDB (app-layer)
    [Rating]          TINYINT          NOT NULL,   -- 1–5 scale
    [ReviewTitle]     NVARCHAR(200)    NULL,
    [ReviewText]      NVARCHAR(2000)   NULL,
    [IsAnonymous]     BIT              NOT NULL CONSTRAINT [DF_DoctorRating_IsAnonymous] DEFAULT (0),
    [IsVerified]      BIT              NOT NULL CONSTRAINT [DF_DoctorRating_IsVerified] DEFAULT (0),
    [IsPublished]     BIT              NOT NULL CONSTRAINT [DF_DoctorRating_IsPublished] DEFAULT (0),
    -- Standard audit columns
    [CreatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorRating_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(256)    NOT NULL,
    [UpdatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_DoctorRating_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]       NVARCHAR(256)    NOT NULL,
    [IsDeleted]       BIT              NOT NULL CONSTRAINT [DF_DoctorRating_IsDeleted] DEFAULT (0),
    [RowVersion]      ROWVERSION       NOT NULL,

    CONSTRAINT [PK_DoctorRating] PRIMARY KEY CLUSTERED ([DoctorRatingId] ASC),
    CONSTRAINT [FK_DoctorRating_Doctor] FOREIGN KEY ([DoctorId]) REFERENCES [dbo].[Doctor]([DoctorId]),
    CONSTRAINT [CK_DoctorRating_Rating] CHECK ([Rating] BETWEEN 1 AND 5),
    CONSTRAINT [UQ_DoctorRating_AppointmentId] UNIQUE NONCLUSTERED ([AppointmentId])  -- One review per appointment
);
GO

PRINT 'DoctorDB tables created successfully.';
GO
