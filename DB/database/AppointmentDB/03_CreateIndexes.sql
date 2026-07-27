-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Appointment Scheduling
-- Database:     AppointmentDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes for AppointmentDB covering
--               the highest-frequency query patterns: patient
--               appointment history, doctor daily schedule,
--               status-based queues, waiting list matching,
--               and clinical note retrieval.
-- ============================================================

USE [AppointmentDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- Appointment table indexes  (highest query volume table)
-- --------------------------------------------------------

-- Patient appointment history (patient portal)
CREATE NONCLUSTERED INDEX [IX_Appointment_PatientId_AppointmentDate]
    ON [dbo].[Appointment] ([PatientId], [AppointmentDate] DESC)
    INCLUDE ([AppointmentId], [AppointmentNumber], [DoctorId], [AppointmentStatusId], [AppointmentTypeId])
    WHERE [IsDeleted] = 0;
GO

-- Doctor's daily schedule (doctor portal & receptionist view)
CREATE NONCLUSTERED INDEX [IX_Appointment_DoctorId_AppointmentDate]
    ON [dbo].[Appointment] ([DoctorId], [AppointmentDate], [StartTime])
    INCLUDE ([AppointmentId], [AppointmentNumber], [PatientId], [AppointmentStatusId], [RoomNumber])
    WHERE [IsDeleted] = 0;
GO

-- Status-based operational queue (reception worklist)
CREATE NONCLUSTERED INDEX [IX_Appointment_AppointmentStatusId_AppointmentDate]
    ON [dbo].[Appointment] ([AppointmentStatusId], [AppointmentDate], [StartTime])
    INCLUDE ([AppointmentId], [PatientId], [DoctorId])
    WHERE [IsDeleted] = 0;
GO

-- AppointmentNumber lookup (search by reference)
CREATE NONCLUSTERED INDEX [IX_Appointment_AppointmentNumber]
    ON [dbo].[Appointment] ([AppointmentNumber])
    INCLUDE ([AppointmentId], [PatientId], [DoctorId], [AppointmentDate])
    WHERE [IsDeleted] = 0;
GO

-- Slot availability reference (deduplication check)
CREATE NONCLUSTERED INDEX [IX_Appointment_AvailabilitySlotId]
    ON [dbo].[Appointment] ([AvailabilitySlotId])
    WHERE [AvailabilitySlotId] IS NOT NULL AND [IsDeleted] = 0;
GO

-- Recurring series navigation
CREATE NONCLUSTERED INDEX [IX_Appointment_ParentAppointmentId]
    ON [dbo].[Appointment] ([ParentAppointmentId])
    WHERE [ParentAppointmentId] IS NOT NULL AND [IsDeleted] = 0;
GO

-- Composite: doctor + date + status for dashboard KPIs
CREATE NONCLUSTERED INDEX [IX_Appointment_DoctorId_Date_Status]
    ON [dbo].[Appointment] ([DoctorId], [AppointmentDate], [AppointmentStatusId])
    WHERE [IsDeleted] = 0;
GO

-- Telemedicine appointments pending link activation
CREATE NONCLUSTERED INDEX [IX_Appointment_IsTelemedicine_Date]
    ON [dbo].[Appointment] ([IsTelemedicine], [AppointmentDate])
    INCLUDE ([AppointmentId], [PatientId], [DoctorId], [TelemedicineUrl])
    WHERE [IsTelemedicine] = 1 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- AppointmentStatusHistory table indexes
-- --------------------------------------------------------

-- Status history per appointment (chronological timeline)
CREATE NONCLUSTERED INDEX [IX_AppStatusHistory_AppointmentId_ChangedAt]
    ON [dbo].[AppointmentStatusHistory] ([AppointmentId], [ChangedAt] DESC)
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- AppointmentCheckIn table indexes
-- --------------------------------------------------------

-- Check-in lookup by appointment
CREATE NONCLUSTERED INDEX [IX_AppCheckIn_AppointmentId]
    ON [dbo].[AppointmentCheckIn] ([AppointmentId])
    WHERE [IsDeleted] = 0;
GO

-- Daily no-show / late reporting
CREATE NONCLUSTERED INDEX [IX_AppCheckIn_ArrivalStatus_CheckedInAt]
    ON [dbo].[AppointmentCheckIn] ([ArrivalStatus], [CheckedInAt])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- WaitingList table indexes
-- --------------------------------------------------------

-- Active waiting list per doctor (slot-match job)
CREATE NONCLUSTERED INDEX [IX_WaitingList_DoctorId_Status]
    ON [dbo].[WaitingList] ([DoctorId], [Status])
    INCLUDE ([PatientId], [AppointmentTypeId], [Priority], [RequestedDateFrom], [RequestedDateTo])
    WHERE [IsDeleted] = 0;
GO

-- Active waiting list per patient
CREATE NONCLUSTERED INDEX [IX_WaitingList_PatientId_Status]
    ON [dbo].[WaitingList] ([PatientId], [Status])
    WHERE [IsDeleted] = 0;
GO

-- Priority-ordered waiting queue for a doctor
CREATE NONCLUSTERED INDEX [IX_WaitingList_DoctorId_Priority_CreatedDate]
    ON [dbo].[WaitingList] ([DoctorId], [Priority], [CreatedDate])
    WHERE [Status] = N'Waiting' AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- ClinicalNote table indexes
-- --------------------------------------------------------

-- Notes per appointment
CREATE NONCLUSTERED INDEX [IX_ClinicalNote_AppointmentId]
    ON [dbo].[ClinicalNote] ([AppointmentId])
    INCLUDE ([ClinicalNoteId], [IsSigned], [NoteDate])
    WHERE [IsDeleted] = 0;
GO

-- All notes authored by a doctor
CREATE NONCLUSTERED INDEX [IX_ClinicalNote_DoctorId_NoteDate]
    ON [dbo].[ClinicalNote] ([DoctorId], [NoteDate] DESC)
    WHERE [IsDeleted] = 0;
GO

-- Patient longitudinal note history
CREATE NONCLUSTERED INDEX [IX_ClinicalNote_PatientId_NoteDate]
    ON [dbo].[ClinicalNote] ([PatientId], [NoteDate] DESC)
    INCLUDE ([AppointmentId], [IsSigned], [FollowUpRequired])
    WHERE [IsDeleted] = 0;
GO

-- Unsigned notes pending doctor signature
CREATE NONCLUSTERED INDEX [IX_ClinicalNote_DoctorId_IsSigned]
    ON [dbo].[ClinicalNote] ([DoctorId], [IsSigned])
    WHERE [IsSigned] = 0 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- Prescription table indexes
-- --------------------------------------------------------

-- Active prescriptions per patient
CREATE NONCLUSTERED INDEX [IX_Prescription_PatientId_Status]
    ON [dbo].[Prescription] ([PatientId], [Status])
    INCLUDE ([PrescriptionId], [MedicationName], [Dosage], [Frequency])
    WHERE [IsDeleted] = 0;
GO

-- Prescriptions per appointment
CREATE NONCLUSTERED INDEX [IX_Prescription_AppointmentId]
    ON [dbo].[Prescription] ([AppointmentId])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- AppointmentCancellation table indexes
-- --------------------------------------------------------

-- Cancellation reporting by date
CREATE NONCLUSTERED INDEX [IX_AppCancellation_CancelledAt]
    ON [dbo].[AppointmentCancellation] ([CancelledAt])
    INCLUDE ([AppointmentId], [CancellationReasonId], [CancelledByRole])
    WHERE [IsDeleted] = 0;
GO

PRINT 'AppointmentDB indexes created successfully.';
GO
