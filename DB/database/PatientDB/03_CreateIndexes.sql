-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Patient Management
-- Database:     PatientDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes for PatientDB covering
--               patient search, insurance lookup, allergy
--               alerts, vital sign queries, and history.
-- ============================================================

USE [PatientDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- Patient table indexes
-- --------------------------------------------------------

-- PatientNumber lookup (most frequent single-key lookup)
CREATE NONCLUSTERED INDEX [IX_Patient_PatientNumber]
    ON [dbo].[Patient] ([PatientNumber])
    INCLUDE ([PatientId], [FirstName], [LastName], [DateOfBirth], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- UserId link from AuthDB (cross-service identity join at app layer)
CREATE NONCLUSTERED INDEX [IX_Patient_UserId]
    ON [dbo].[Patient] ([UserId])
    INCLUDE ([PatientId], [PatientNumber], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Full name search (admin / receptionist search)
CREATE NONCLUSTERED INDEX [IX_Patient_LastName_FirstName]
    ON [dbo].[Patient] ([LastName], [FirstName])
    INCLUDE ([PatientId], [PatientNumber], [DateOfBirth], [PrimaryPhone])
    WHERE [IsDeleted] = 0;
GO

-- Email lookup for patient portal login reconciliation
CREATE NONCLUSTERED INDEX [IX_Patient_Email]
    ON [dbo].[Patient] ([Email])
    WHERE [Email] IS NOT NULL AND [IsDeleted] = 0;
GO

-- Date of birth for duplicate detection
CREATE NONCLUSTERED INDEX [IX_Patient_DateOfBirth]
    ON [dbo].[Patient] ([DateOfBirth])
    INCLUDE ([PatientId], [FirstName], [LastName])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PatientInsurance table indexes
-- --------------------------------------------------------

-- All insurance records for a patient
CREATE NONCLUSTERED INDEX [IX_PatientInsurance_PatientId]
    ON [dbo].[PatientInsurance] ([PatientId])
    INCLUDE ([InsuranceProviderId], [PolicyNumber], [IsPrimary], [IsActive], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Insurance lookup by policy number (billing reconciliation)
CREATE NONCLUSTERED INDEX [IX_PatientInsurance_PolicyNumber]
    ON [dbo].[PatientInsurance] ([PolicyNumber])
    WHERE [IsDeleted] = 0;
GO

-- Active primary insurance per patient (billing query)
CREATE NONCLUSTERED INDEX [IX_PatientInsurance_PatientId_IsPrimary_IsActive]
    ON [dbo].[PatientInsurance] ([PatientId], [IsPrimary], [IsActive])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PatientAllergy table indexes
-- --------------------------------------------------------

-- All allergies for a patient (pre-prescription safety check)
CREATE NONCLUSTERED INDEX [IX_PatientAllergy_PatientId]
    ON [dbo].[PatientAllergy] ([PatientId])
    INCLUDE ([AllergenName], [AllergySeverityId], [IsActive], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Active severe allergies (alert prioritization)
CREATE NONCLUSTERED INDEX [IX_PatientAllergy_PatientId_IsActive]
    ON [dbo].[PatientAllergy] ([PatientId], [IsActive])
    INCLUDE ([AllergenName], [AllergySeverityId])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- MedicalHistory table indexes
-- --------------------------------------------------------

-- Patient history listing (chronological)
CREATE NONCLUSTERED INDEX [IX_MedicalHistory_PatientId]
    ON [dbo].[MedicalHistory] ([PatientId], [DiagnosisDate] DESC)
    INCLUDE ([IcdCode], [DiagnosisName], [IsChronic], [IsResolved])
    WHERE [IsDeleted] = 0;
GO

-- ICD code search for population health reporting
CREATE NONCLUSTERED INDEX [IX_MedicalHistory_IcdCode]
    ON [dbo].[MedicalHistory] ([IcdCode])
    INCLUDE ([PatientId], [DiagnosisDate])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PatientMedication table indexes
-- --------------------------------------------------------

-- Current medications per patient
CREATE NONCLUSTERED INDEX [IX_PatientMedication_PatientId_IsCurrentlyTaking]
    ON [dbo].[PatientMedication] ([PatientId], [IsCurrentlyTaking])
    INCLUDE ([MedicationId], [Dosage], [Frequency])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- VitalSign table indexes
-- --------------------------------------------------------

-- Vitals by patient ordered most recent first
CREATE NONCLUSTERED INDEX [IX_VitalSign_PatientId_RecordedAt]
    ON [dbo].[VitalSign] ([PatientId], [RecordedAt] DESC)
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PatientDocument table indexes
-- --------------------------------------------------------

-- Documents per patient filtered by type
CREATE NONCLUSTERED INDEX [IX_PatientDocument_PatientId_DocumentType]
    ON [dbo].[PatientDocument] ([PatientId], [DocumentType])
    WHERE [IsDeleted] = 0;
GO

-- EmergencyContact primary contact per patient
CREATE NONCLUSTERED INDEX [IX_EmergencyContact_PatientId_IsPrimary]
    ON [dbo].[EmergencyContact] ([PatientId], [IsPrimary])
    WHERE [IsDeleted] = 0;
GO

PRINT 'PatientDB indexes created successfully.';
GO
