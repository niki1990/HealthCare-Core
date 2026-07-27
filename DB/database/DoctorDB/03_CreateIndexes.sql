-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Doctor / Provider Management
-- Database:     DoctorDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes for DoctorDB covering
--               doctor search, specialty filtering, schedule
--               lookups, availability slot queries, and
--               leave period checks.
-- ============================================================

USE [DoctorDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- Doctor table indexes
-- --------------------------------------------------------

-- Cross-service identity link from AuthDB
CREATE NONCLUSTERED INDEX [IX_Doctor_UserId]
    ON [dbo].[Doctor] ([UserId])
    INCLUDE ([DoctorId], [DoctorNumber], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Full name search for appointment booking UI
CREATE NONCLUSTERED INDEX [IX_Doctor_LastName_FirstName]
    ON [dbo].[Doctor] ([LastName], [FirstName])
    INCLUDE ([DoctorId], [DoctorNumber], [PrimarySpecialtyId], [IsActive])
    WHERE [IsDeleted] = 0;
GO

-- Active doctors accepting patients (patient-facing search)
CREATE NONCLUSTERED INDEX [IX_Doctor_IsActive_IsAcceptingPatients]
    ON [dbo].[Doctor] ([IsActive], [IsAcceptingPatients])
    INCLUDE ([DoctorId], [FirstName], [LastName], [PrimarySpecialtyId], [DepartmentId])
    WHERE [IsDeleted] = 0;
GO

-- Filter by department
CREATE NONCLUSTERED INDEX [IX_Doctor_DepartmentId]
    ON [dbo].[Doctor] ([DepartmentId])
    INCLUDE ([DoctorId], [FirstName], [LastName], [IsActive])
    WHERE [IsDeleted] = 0;
GO

-- Filter by primary specialty
CREATE NONCLUSTERED INDEX [IX_Doctor_PrimarySpecialtyId]
    ON [dbo].[Doctor] ([PrimarySpecialtyId])
    INCLUDE ([DoctorId], [FirstName], [LastName], [IsActive], [IsAcceptingPatients])
    WHERE [IsDeleted] = 0;
GO

-- License expiry monitoring
CREATE NONCLUSTERED INDEX [IX_Doctor_LicenseExpiryDate]
    ON [dbo].[Doctor] ([LicenseExpiryDate])
    INCLUDE ([DoctorId], [DoctorNumber], [FirstName], [LastName])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- DoctorSpecialty table indexes
-- --------------------------------------------------------

-- All specialties for a given doctor
CREATE NONCLUSTERED INDEX [IX_DoctorSpecialty_DoctorId]
    ON [dbo].[DoctorSpecialty] ([DoctorId])
    INCLUDE ([SpecialtyId], [IsPrimary])
    WHERE [IsDeleted] = 0;
GO

-- All doctors in a given specialty (reverse lookup)
CREATE NONCLUSTERED INDEX [IX_DoctorSpecialty_SpecialtyId]
    ON [dbo].[DoctorSpecialty] ([SpecialtyId])
    INCLUDE ([DoctorId], [IsPrimary])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- WorkSchedule table indexes
-- --------------------------------------------------------

-- Active schedules for a doctor
CREATE NONCLUSTERED INDEX [IX_WorkSchedule_DoctorId_IsActive]
    ON [dbo].[WorkSchedule] ([DoctorId], [IsActive])
    INCLUDE ([WorkScheduleId], [ScheduleName], [EffectiveFrom], [EffectiveTo])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- WorkScheduleDay table indexes
-- --------------------------------------------------------

-- Slot generation: all active days in a schedule
CREATE NONCLUSTERED INDEX [IX_WorkScheduleDay_WorkScheduleId]
    ON [dbo].[WorkScheduleDay] ([WorkScheduleId])
    INCLUDE ([DayOfWeek], [StartTime], [EndTime], [SlotDurationMinutes], [IsActive])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- AvailabilitySlot table indexes  (highest query volume)
-- --------------------------------------------------------

-- Patient-facing slot search: find available slots by doctor and date
CREATE NONCLUSTERED INDEX [IX_AvailabilitySlot_DoctorId_SlotDate_Status]
    ON [dbo].[AvailabilitySlot] ([DoctorId], [SlotDate], [SlotStatus])
    INCLUDE ([AvailabilitySlotId], [StartTime], [EndTime], [MaxCapacity], [BookedCount])
    WHERE [IsDeleted] = 0;
GO

-- Date-range slot search (calendar view)
CREATE NONCLUSTERED INDEX [IX_AvailabilitySlot_DoctorId_SlotDate]
    ON [dbo].[AvailabilitySlot] ([DoctorId], [SlotDate])
    INCLUDE ([SlotStatus], [StartTime], [EndTime], [BookedCount], [MaxCapacity])
    WHERE [IsDeleted] = 0;
GO

-- Availability by date across all doctors (admin dashboard)
CREATE NONCLUSTERED INDEX [IX_AvailabilitySlot_SlotDate_Status]
    ON [dbo].[AvailabilitySlot] ([SlotDate], [SlotStatus])
    INCLUDE ([DoctorId], [StartTime], [EndTime])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- DoctorLeave table indexes
-- --------------------------------------------------------

-- Leave periods per doctor (used by scheduling engine)
CREATE NONCLUSTERED INDEX [IX_DoctorLeave_DoctorId_Status]
    ON [dbo].[DoctorLeave] ([DoctorId], [Status])
    INCLUDE ([StartDate], [EndDate], [LeaveTypeId])
    WHERE [IsDeleted] = 0;
GO

-- Date-range overlap check for leave conflicts
CREATE NONCLUSTERED INDEX [IX_DoctorLeave_DoctorId_StartDate_EndDate]
    ON [dbo].[DoctorLeave] ([DoctorId], [StartDate], [EndDate])
    WHERE [Status] = N'Approved' AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- DoctorRating table indexes
-- --------------------------------------------------------

-- Average rating calculation per doctor
CREATE NONCLUSTERED INDEX [IX_DoctorRating_DoctorId_IsPublished]
    ON [dbo].[DoctorRating] ([DoctorId], [IsPublished])
    INCLUDE ([Rating], [CreatedDate])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- DoctorQualification table indexes
-- --------------------------------------------------------

-- Credential listing per doctor
CREATE NONCLUSTERED INDEX [IX_DoctorQualification_DoctorId]
    ON [dbo].[DoctorQualification] ([DoctorId])
    INCLUDE ([QualificationTypeId], [QualificationName], [IsVerified])
    WHERE [IsDeleted] = 0;
GO

PRINT 'DoctorDB indexes created successfully.';
GO
