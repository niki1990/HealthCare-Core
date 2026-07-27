-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Patient Management
-- Database:     PatientDB
-- Script:       02_CreateTables.sql
-- Description:  All patient domain tables normalized to 3NF.
--               Covers lookup tables, demographics, medical
--               history, insurance, allergies, vitals, and
--               emergency contacts.
-- ============================================================

USE [PatientDB];
GO

-- ============================================================
-- TABLE: Gender  (Lookup)
-- Why: Normalized gender reference table avoids string
--      duplication and supports future additions without
--      schema changes.
-- ============================================================
CREATE TABLE [dbo].[Gender]
(
    [GenderId]    UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Gender_GenderId] DEFAULT (NEWSEQUENTIALID()),
    [GenderCode]  NVARCHAR(10)     NOT NULL,
    [GenderName]  NVARCHAR(50)     NOT NULL,
    [CreatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_Gender_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]   NVARCHAR(256)    NOT NULL,
    [UpdatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_Gender_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]   NVARCHAR(256)    NOT NULL,
    [IsDeleted]   BIT              NOT NULL CONSTRAINT [DF_Gender_IsDeleted] DEFAULT (0),
    [RowVersion]  ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Gender] PRIMARY KEY CLUSTERED ([GenderId] ASC),
    CONSTRAINT [UQ_Gender_GenderCode] UNIQUE NONCLUSTERED ([GenderCode])
);
GO

-- ============================================================
-- TABLE: BloodType  (Lookup)
-- Why: Normalizes blood type reference data critical for
--      emergency clinical decisions.
-- ============================================================
CREATE TABLE [dbo].[BloodType]
(
    [BloodTypeId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_BloodType_BloodTypeId] DEFAULT (NEWSEQUENTIALID()),
    [BloodTypeCode] NVARCHAR(5)      NOT NULL,   -- 'A+', 'O-', etc.
    [BloodTypeName] NVARCHAR(50)     NOT NULL,
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_BloodType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_BloodType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_BloodType_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_BloodType] PRIMARY KEY CLUSTERED ([BloodTypeId] ASC),
    CONSTRAINT [UQ_BloodType_BloodTypeCode] UNIQUE NONCLUSTERED ([BloodTypeCode])
);
GO

-- ============================================================
-- TABLE: MaritalStatus  (Lookup)
-- Why: Normalized marital status used in demographics and
--      insurance eligibility determination.
-- ============================================================
CREATE TABLE [dbo].[MaritalStatus]
(
    [MaritalStatusId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_MaritalStatus_Id] DEFAULT (NEWSEQUENTIALID()),
    [StatusCode]        NVARCHAR(10)     NOT NULL,
    [StatusName]        NVARCHAR(50)     NOT NULL,
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_MaritalStatus_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_MaritalStatus_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_MaritalStatus_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_MaritalStatus] PRIMARY KEY CLUSTERED ([MaritalStatusId] ASC),
    CONSTRAINT [UQ_MaritalStatus_StatusCode] UNIQUE NONCLUSTERED ([StatusCode])
);
GO

-- ============================================================
-- TABLE: AllergyType  (Lookup)
-- Why: Classifies allergies (Drug, Food, Environmental, etc.)
--      enabling clinical filtering and safety alerts.
-- ============================================================
CREATE TABLE [dbo].[AllergyType]
(
    [AllergyTypeId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AllergyType_Id] DEFAULT (NEWSEQUENTIALID()),
    [TypeCode]        NVARCHAR(20)     NOT NULL,
    [TypeName]        NVARCHAR(100)    NOT NULL,
    [Description]     NVARCHAR(500)    NULL,
    [CreatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_AllergyType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(256)    NOT NULL,
    [UpdatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_AllergyType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]       NVARCHAR(256)    NOT NULL,
    [IsDeleted]       BIT              NOT NULL CONSTRAINT [DF_AllergyType_IsDeleted] DEFAULT (0),
    [RowVersion]      ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AllergyType] PRIMARY KEY CLUSTERED ([AllergyTypeId] ASC),
    CONSTRAINT [UQ_AllergyType_TypeCode] UNIQUE NONCLUSTERED ([TypeCode])
);
GO

-- ============================================================
-- TABLE: AllergySeverity  (Lookup)
-- Why: Standardizes severity levels (Mild, Moderate, Severe,
--      Life-Threatening) for clinical triage and alerts.
-- ============================================================
CREATE TABLE [dbo].[AllergySeverity]
(
    [AllergySeverityId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AllergySeverity_Id] DEFAULT (NEWSEQUENTIALID()),
    [SeverityCode]      NVARCHAR(20)     NOT NULL,
    [SeverityName]      NVARCHAR(50)     NOT NULL,
    [SeverityLevel]     INT              NOT NULL,   -- 1=Mild, 2=Moderate, 3=Severe, 4=Life-Threatening
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_AllergySeverity_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_AllergySeverity_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_AllergySeverity_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_AllergySeverity] PRIMARY KEY CLUSTERED ([AllergySeverityId] ASC),
    CONSTRAINT [UQ_AllergySeverity_SeverityCode] UNIQUE NONCLUSTERED ([SeverityCode]),
    CONSTRAINT [CK_AllergySeverity_Level] CHECK ([SeverityLevel] BETWEEN 1 AND 4)
);
GO

-- ============================================================
-- TABLE: InsuranceProvider  (Lookup)
-- Why: Centralizes insurance company master data to avoid
--      duplication across patient insurance records.
-- ============================================================
CREATE TABLE [dbo].[InsuranceProvider]
(
    [InsuranceProviderId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_InsuranceProvider_Id] DEFAULT (NEWSEQUENTIALID()),
    [ProviderName]         NVARCHAR(200)    NOT NULL,
    [ProviderCode]         NVARCHAR(50)     NOT NULL,
    [ContactPhone]         NVARCHAR(20)     NULL,
    [ContactEmail]         NVARCHAR(320)    NULL,
    [Website]              NVARCHAR(500)    NULL,
    [Address]              NVARCHAR(500)    NULL,
    [IsActive]             BIT              NOT NULL CONSTRAINT [DF_InsuranceProvider_IsActive] DEFAULT (1),
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsuranceProvider_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsuranceProvider_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_InsuranceProvider_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_InsuranceProvider] PRIMARY KEY CLUSTERED ([InsuranceProviderId] ASC),
    CONSTRAINT [UQ_InsuranceProvider_ProviderCode] UNIQUE NONCLUSTERED ([ProviderCode])
);
GO

-- ============================================================
-- TABLE: Patient
-- Why: Core demographic record for every registered patient.
--      Stores PHI (Protected Health Information) subject to
--      HIPAA. UserId references AuthDB.User (cross-service
--      link maintained at application layer, not via FK).
-- ============================================================
CREATE TABLE [dbo].[Patient]
(
    [PatientId]           UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Patient_PatientId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]              UNIQUEIDENTIFIER NOT NULL,   -- Reference to AuthDB.User (app-layer only)
    [PatientNumber]       NVARCHAR(20)     NOT NULL,   -- Human-readable MRN (Medical Record Number)
    [FirstName]           NVARCHAR(100)    NOT NULL,
    [MiddleName]          NVARCHAR(100)    NULL,
    [LastName]            NVARCHAR(100)    NOT NULL,
    [DateOfBirth]         DATE             NOT NULL,
    [GenderId]            UNIQUEIDENTIFIER NOT NULL,
    [MaritalStatusId]     UNIQUEIDENTIFIER NULL,
    [BloodTypeId]         UNIQUEIDENTIFIER NULL,
    [NationalId]          NVARCHAR(50)     NULL,       -- National ID / SSN (encrypted at rest)
    [PassportNumber]      NVARCHAR(50)     NULL,
    [Nationality]         NVARCHAR(100)    NULL,
    [PrimaryPhone]        NVARCHAR(20)     NOT NULL,
    [SecondaryPhone]      NVARCHAR(20)     NULL,
    [Email]               NVARCHAR(320)    NULL,
    [AddressLine1]        NVARCHAR(200)    NULL,
    [AddressLine2]        NVARCHAR(200)    NULL,
    [City]                NVARCHAR(100)    NULL,
    [State]               NVARCHAR(100)    NULL,
    [PostalCode]          NVARCHAR(20)     NULL,
    [Country]             NVARCHAR(100)    NULL CONSTRAINT [DF_Patient_Country] DEFAULT (N'United States'),
    [IsActive]            BIT              NOT NULL CONSTRAINT [DF_Patient_IsActive] DEFAULT (1),
    [RegistrationDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_Patient_RegistrationDate] DEFAULT (SYSUTCDATETIME()),
    [ProfilePhotoUrl]     NVARCHAR(1000)   NULL,
    [Notes]               NVARCHAR(MAX)    NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Patient_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Patient_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_Patient_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Patient] PRIMARY KEY CLUSTERED ([PatientId] ASC),
    CONSTRAINT [FK_Patient_Gender] FOREIGN KEY ([GenderId]) REFERENCES [dbo].[Gender]([GenderId]),
    CONSTRAINT [FK_Patient_MaritalStatus] FOREIGN KEY ([MaritalStatusId]) REFERENCES [dbo].[MaritalStatus]([MaritalStatusId]),
    CONSTRAINT [FK_Patient_BloodType] FOREIGN KEY ([BloodTypeId]) REFERENCES [dbo].[BloodType]([BloodTypeId]),
    CONSTRAINT [UQ_Patient_PatientNumber] UNIQUE NONCLUSTERED ([PatientNumber]),
    CONSTRAINT [UQ_Patient_UserId] UNIQUE NONCLUSTERED ([UserId]),
    CONSTRAINT [CK_Patient_DateOfBirth] CHECK ([DateOfBirth] <= CAST(GETUTCDATE() AS DATE))
);
GO

-- ============================================================
-- TABLE: EmergencyContact
-- Why: HIPAA and clinical protocols require at least one
--      emergency contact per patient. Stored separately to
--      support multiple contacts with priority ordering.
-- ============================================================
CREATE TABLE [dbo].[EmergencyContact]
(
    [EmergencyContactId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_EmergencyContact_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]          UNIQUEIDENTIFIER NOT NULL,
    [FirstName]          NVARCHAR(100)    NOT NULL,
    [LastName]           NVARCHAR(100)    NOT NULL,
    [Relationship]       NVARCHAR(100)    NOT NULL,   -- 'Spouse', 'Parent', 'Sibling', etc.
    [PrimaryPhone]       NVARCHAR(20)     NOT NULL,
    [SecondaryPhone]     NVARCHAR(20)     NULL,
    [Email]              NVARCHAR(320)    NULL,
    [Address]            NVARCHAR(500)    NULL,
    [IsPrimary]          BIT              NOT NULL CONSTRAINT [DF_EmergencyContact_IsPrimary] DEFAULT (0),
    [Priority]           INT              NOT NULL CONSTRAINT [DF_EmergencyContact_Priority] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_EmergencyContact_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(256)    NOT NULL,
    [UpdatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_EmergencyContact_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]          NVARCHAR(256)    NOT NULL,
    [IsDeleted]          BIT              NOT NULL CONSTRAINT [DF_EmergencyContact_IsDeleted] DEFAULT (0),
    [RowVersion]         ROWVERSION       NOT NULL,

    CONSTRAINT [PK_EmergencyContact] PRIMARY KEY CLUSTERED ([EmergencyContactId] ASC),
    CONSTRAINT [FK_EmergencyContact_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [CK_EmergencyContact_Priority] CHECK ([Priority] >= 1)
);
GO

-- ============================================================
-- TABLE: PatientInsurance
-- Why: A patient may have multiple insurance plans (primary,
--      secondary, tertiary). This table tracks all policies
--      linked to a patient with coverage dates and status.
-- ============================================================
CREATE TABLE [dbo].[PatientInsurance]
(
    [PatientInsuranceId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PatientInsurance_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]            UNIQUEIDENTIFIER NOT NULL,
    [InsuranceProviderId]  UNIQUEIDENTIFIER NOT NULL,
    [PolicyNumber]         NVARCHAR(100)    NOT NULL,
    [GroupNumber]          NVARCHAR(100)    NULL,
    [PlanName]             NVARCHAR(200)    NULL,
    [PolicyHolderName]     NVARCHAR(200)    NOT NULL,
    [PolicyHolderDOB]      DATE             NULL,
    [Relationship]         NVARCHAR(50)     NOT NULL CONSTRAINT [DF_PatientInsurance_Relationship] DEFAULT (N'Self'),
    [EffectiveDate]        DATE             NOT NULL,
    [ExpiryDate]           DATE             NULL,
    [CopayAmount]          DECIMAL(18,2)    NULL,
    [DeductibleAmount]     DECIMAL(18,2)    NULL,
    [CoInsurancePercent]   DECIMAL(5,2)     NULL,
    [IsPrimary]            BIT              NOT NULL CONSTRAINT [DF_PatientInsurance_IsPrimary] DEFAULT (1),
    [IsActive]             BIT              NOT NULL CONSTRAINT [DF_PatientInsurance_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientInsurance_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientInsurance_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_PatientInsurance_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PatientInsurance] PRIMARY KEY CLUSTERED ([PatientInsuranceId] ASC),
    CONSTRAINT [FK_PatientInsurance_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [FK_PatientInsurance_InsuranceProvider] FOREIGN KEY ([InsuranceProviderId]) REFERENCES [dbo].[InsuranceProvider]([InsuranceProviderId]),
    CONSTRAINT [CK_PatientInsurance_Dates] CHECK ([ExpiryDate] IS NULL OR [ExpiryDate] >= [EffectiveDate]),
    CONSTRAINT [CK_PatientInsurance_CoInsurance] CHECK ([CoInsurancePercent] IS NULL OR ([CoInsurancePercent] BETWEEN 0 AND 100)),
    CONSTRAINT [CK_PatientInsurance_Copay] CHECK ([CopayAmount] IS NULL OR [CopayAmount] >= 0),
    CONSTRAINT [CK_PatientInsurance_Deductible] CHECK ([DeductibleAmount] IS NULL OR [DeductibleAmount] >= 0)
);
GO

-- ============================================================
-- TABLE: PatientAllergy
-- Why: Tracks all known patient allergies with type, severity,
--      reactions, and onset date. Critical for medication
--      safety checks at the point of care.
-- ============================================================
CREATE TABLE [dbo].[PatientAllergy]
(
    [PatientAllergyId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PatientAllergy_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]         UNIQUEIDENTIFIER NOT NULL,
    [AllergyTypeId]     UNIQUEIDENTIFIER NOT NULL,
    [AllergySeverityId] UNIQUEIDENTIFIER NOT NULL,
    [AllergenName]      NVARCHAR(200)    NOT NULL,   -- 'Penicillin', 'Peanuts', 'Latex'
    [ReactionDescription] NVARCHAR(1000) NULL,
    [OnsetDate]         DATE             NULL,
    [IsActive]          BIT              NOT NULL CONSTRAINT [DF_PatientAllergy_IsActive] DEFAULT (1),
    [VerifiedBy]        NVARCHAR(256)    NULL,       -- Clinician who verified
    [VerifiedDate]      DATETIME2(7)     NULL,
    [Notes]             NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientAllergy_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientAllergy_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_PatientAllergy_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PatientAllergy] PRIMARY KEY CLUSTERED ([PatientAllergyId] ASC),
    CONSTRAINT [FK_PatientAllergy_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [FK_PatientAllergy_AllergyType] FOREIGN KEY ([AllergyTypeId]) REFERENCES [dbo].[AllergyType]([AllergyTypeId]),
    CONSTRAINT [FK_PatientAllergy_AllergySeverity] FOREIGN KEY ([AllergySeverityId]) REFERENCES [dbo].[AllergySeverity]([AllergySeverityId])
);
GO

-- ============================================================
-- TABLE: MedicalHistory
-- Why: Stores chronic conditions and past diagnoses using
--      ICD-10 codes. Provides longitudinal clinical context
--      for treating physicians.
-- ============================================================
CREATE TABLE [dbo].[MedicalHistory]
(
    [MedicalHistoryId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_MedicalHistory_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]        UNIQUEIDENTIFIER NOT NULL,
    [IcdCode]          NVARCHAR(20)     NOT NULL,    -- ICD-10 code, e.g., 'E11.9'
    [DiagnosisName]    NVARCHAR(500)    NOT NULL,
    [DiagnosisDate]    DATE             NULL,
    [ResolvedDate]     DATE             NULL,
    [IsChronic]        BIT              NOT NULL CONSTRAINT [DF_MedicalHistory_IsChronic] DEFAULT (0),
    [IsResolved]       BIT              NOT NULL CONSTRAINT [DF_MedicalHistory_IsResolved] DEFAULT (0),
    [Notes]            NVARCHAR(2000)   NULL,
    [RecordedBy]       NVARCHAR(256)    NULL,
    -- Standard audit columns
    [CreatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_MedicalHistory_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]        NVARCHAR(256)    NOT NULL,
    [UpdatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_MedicalHistory_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]        NVARCHAR(256)    NOT NULL,
    [IsDeleted]        BIT              NOT NULL CONSTRAINT [DF_MedicalHistory_IsDeleted] DEFAULT (0),
    [RowVersion]       ROWVERSION       NOT NULL,

    CONSTRAINT [PK_MedicalHistory] PRIMARY KEY CLUSTERED ([MedicalHistoryId] ASC),
    CONSTRAINT [FK_MedicalHistory_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [CK_MedicalHistory_Dates] CHECK ([ResolvedDate] IS NULL OR [ResolvedDate] >= [DiagnosisDate])
);
GO

-- ============================================================
-- TABLE: Medication
-- Why: Lookup table for known medications enabling consistency
--      across patient medication records and allergy checks.
-- ============================================================
CREATE TABLE [dbo].[Medication]
(
    [MedicationId]    UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Medication_Id] DEFAULT (NEWSEQUENTIALID()),
    [MedicationName]  NVARCHAR(300)    NOT NULL,
    [GenericName]     NVARCHAR(300)    NULL,
    [NdcCode]         NVARCHAR(20)     NULL,    -- National Drug Code
    [DrugClass]       NVARCHAR(200)    NULL,
    [IsActive]        BIT              NOT NULL CONSTRAINT [DF_Medication_IsActive] DEFAULT (1),
    [CreatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_Medication_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(256)    NOT NULL,
    [UpdatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_Medication_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]       NVARCHAR(256)    NOT NULL,
    [IsDeleted]       BIT              NOT NULL CONSTRAINT [DF_Medication_IsDeleted] DEFAULT (0),
    [RowVersion]      ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Medication] PRIMARY KEY CLUSTERED ([MedicationId] ASC)
);
GO

-- Filtered unique index on NdcCode (WHERE not supported inline in UNIQUE constraint)
CREATE UNIQUE NONCLUSTERED INDEX [UQ_Medication_NdcCode]
    ON [dbo].[Medication] ([NdcCode])
    WHERE [NdcCode] IS NOT NULL;
GO

-- ============================================================
-- TABLE: PatientMedication
-- Why: Tracks current and past medications for a patient.
--      Provides medication history for drug interaction checks
--      and clinical continuity of care.
-- ============================================================
CREATE TABLE [dbo].[PatientMedication]
(
    [PatientMedicationId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PatientMedication_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]           UNIQUEIDENTIFIER NOT NULL,
    [MedicationId]        UNIQUEIDENTIFIER NOT NULL,
    [Dosage]              NVARCHAR(100)    NOT NULL,   -- e.g., '500mg'
    [Frequency]           NVARCHAR(100)    NOT NULL,   -- e.g., 'Twice daily'
    [Route]               NVARCHAR(50)     NULL,       -- 'Oral', 'IV', 'Topical'
    [StartDate]           DATE             NOT NULL,
    [EndDate]             DATE             NULL,
    [PrescribedBy]        NVARCHAR(256)    NULL,
    [IsCurrentlyTaking]   BIT              NOT NULL CONSTRAINT [DF_PatientMedication_IsCurrentlyTaking] DEFAULT (1),
    [Notes]               NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientMedication_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientMedication_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_PatientMedication_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PatientMedication] PRIMARY KEY CLUSTERED ([PatientMedicationId] ASC),
    CONSTRAINT [FK_PatientMedication_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [FK_PatientMedication_Medication] FOREIGN KEY ([MedicationId]) REFERENCES [dbo].[Medication]([MedicationId]),
    CONSTRAINT [CK_PatientMedication_Dates] CHECK ([EndDate] IS NULL OR [EndDate] >= [StartDate])
);
GO

-- ============================================================
-- TABLE: VitalSign
-- Why: Records patient vital measurements at discrete points
--      in time (per visit or monitoring session). Enables
--      trend analysis and deterioration alerting.
-- ============================================================
CREATE TABLE [dbo].[VitalSign]
(
    [VitalSignId]          UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_VitalSign_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]            UNIQUEIDENTIFIER NOT NULL,
    [RecordedAt]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_VitalSign_RecordedAt] DEFAULT (SYSUTCDATETIME()),
    [RecordedBy]           NVARCHAR(256)    NOT NULL,
    [HeightCm]             DECIMAL(5,2)     NULL,
    [WeightKg]             DECIMAL(6,2)     NULL,
    [BmiValue]             DECIMAL(5,2)     NULL,    -- Computed from height/weight
    [TemperatureCelsius]   DECIMAL(4,1)     NULL,
    [BloodPressureSystolic]    INT          NULL,    -- mmHg
    [BloodPressureDiastolic]   INT          NULL,    -- mmHg
    [HeartRateBpm]         INT              NULL,
    [RespiratoryRateRpm]   INT              NULL,
    [OxygenSaturationPct]  DECIMAL(5,2)     NULL,
    [BloodGlucoseMgDl]     DECIMAL(6,2)     NULL,
    [Notes]                NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_VitalSign_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_VitalSign_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_VitalSign_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_VitalSign] PRIMARY KEY CLUSTERED ([VitalSignId] ASC),
    CONSTRAINT [FK_VitalSign_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId]),
    CONSTRAINT [CK_VitalSign_HeartRate] CHECK ([HeartRateBpm] IS NULL OR ([HeartRateBpm] BETWEEN 20 AND 300)),
    CONSTRAINT [CK_VitalSign_OxygenSat] CHECK ([OxygenSaturationPct] IS NULL OR ([OxygenSaturationPct] BETWEEN 0 AND 100)),
    CONSTRAINT [CK_VitalSign_Temperature] CHECK ([TemperatureCelsius] IS NULL OR ([TemperatureCelsius] BETWEEN 25.0 AND 45.0)),
    CONSTRAINT [CK_VitalSign_Weight] CHECK ([WeightKg] IS NULL OR [WeightKg] > 0),
    CONSTRAINT [CK_VitalSign_Height] CHECK ([HeightCm] IS NULL OR [HeightCm] > 0)
);
GO

-- ============================================================
-- TABLE: PatientDocument
-- Why: Stores references to uploaded documents (lab results,
--      imaging reports, consent forms). Actual files are in
--      blob storage; this table holds metadata only.
-- ============================================================
CREATE TABLE [dbo].[PatientDocument]
(
    [PatientDocumentId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PatientDocument_Id] DEFAULT (NEWSEQUENTIALID()),
    [PatientId]         UNIQUEIDENTIFIER NOT NULL,
    [DocumentType]      NVARCHAR(100)    NOT NULL,   -- 'LabResult', 'ImagingReport', 'ConsentForm'
    [DocumentName]      NVARCHAR(300)    NOT NULL,
    [FileUrl]           NVARCHAR(1000)   NOT NULL,   -- Blob storage URL
    [FileSizeBytes]     BIGINT           NULL,
    [MimeType]          NVARCHAR(100)    NULL,
    [UploadedAt]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientDocument_UploadedAt] DEFAULT (SYSUTCDATETIME()),
    [UploadedBy]        NVARCHAR(256)    NOT NULL,
    [Description]       NVARCHAR(1000)  NULL,
    [IsConfidential]    BIT              NOT NULL CONSTRAINT [DF_PatientDocument_IsConfidential] DEFAULT (0),
    -- Standard audit columns
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientDocument_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PatientDocument_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_PatientDocument_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PatientDocument] PRIMARY KEY CLUSTERED ([PatientDocumentId] ASC),
    CONSTRAINT [FK_PatientDocument_Patient] FOREIGN KEY ([PatientId]) REFERENCES [dbo].[Patient]([PatientId])
);
GO

PRINT 'PatientDB tables created successfully.';
GO
