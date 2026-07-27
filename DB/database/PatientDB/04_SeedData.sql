-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Patient Management
-- Database:     PatientDB
-- Script:       04_SeedData.sql
-- Description:  Seeds all lookup tables and inserts sample
--               patient records with insurance, allergies,
--               medical history, medications, and vitals.
-- ============================================================

USE [PatientDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: Gender
-- ============================================================
INSERT INTO [dbo].[Gender] ([GenderCode], [GenderName], [CreatedBy], [UpdatedBy]) VALUES
    (N'M',   N'Male',              N'system', N'system'),
    (N'F',   N'Female',            N'system', N'system'),
    (N'NB',  N'Non-Binary',        N'system', N'system'),
    (N'O',   N'Other',             N'system', N'system'),
    (N'U',   N'Prefer Not to Say', N'system', N'system');
GO

-- ============================================================
-- SEED: BloodType
-- ============================================================
INSERT INTO [dbo].[BloodType] ([BloodTypeCode], [BloodTypeName], [CreatedBy], [UpdatedBy]) VALUES
    (N'A+',  N'A Positive',  N'system', N'system'),
    (N'A-',  N'A Negative',  N'system', N'system'),
    (N'B+',  N'B Positive',  N'system', N'system'),
    (N'B-',  N'B Negative',  N'system', N'system'),
    (N'AB+', N'AB Positive', N'system', N'system'),
    (N'AB-', N'AB Negative', N'system', N'system'),
    (N'O+',  N'O Positive',  N'system', N'system'),
    (N'O-',  N'O Negative',  N'system', N'system');
GO

-- ============================================================
-- SEED: MaritalStatus
-- ============================================================
INSERT INTO [dbo].[MaritalStatus] ([StatusCode], [StatusName], [CreatedBy], [UpdatedBy]) VALUES
    (N'S',  N'Single',           N'system', N'system'),
    (N'M',  N'Married',          N'system', N'system'),
    (N'D',  N'Divorced',         N'system', N'system'),
    (N'W',  N'Widowed',          N'system', N'system'),
    (N'SP', N'Separated',        N'system', N'system'),
    (N'P',  N'Domestic Partner', N'system', N'system');
GO

-- ============================================================
-- SEED: AllergyType
-- ============================================================
INSERT INTO [dbo].[AllergyType] ([TypeCode], [TypeName], [Description], [CreatedBy], [UpdatedBy]) VALUES
    (N'DRUG',     N'Drug',          N'Reaction to a pharmaceutical agent',          N'system', N'system'),
    (N'FOOD',     N'Food',          N'Reaction to a food substance',                N'system', N'system'),
    (N'ENV',      N'Environmental', N'Reaction to environmental allergens',         N'system', N'system'),
    (N'LATEX',    N'Latex',         N'Reaction to latex materials',                 N'system', N'system'),
    (N'CONTRAST', N'Contrast Dye',  N'Reaction to imaging contrast agents',         N'system', N'system'),
    (N'OTHER',    N'Other',         N'Other unclassified allergen',                 N'system', N'system');
GO

-- ============================================================
-- SEED: AllergySeverity
-- ============================================================
INSERT INTO [dbo].[AllergySeverity] ([SeverityCode], [SeverityName], [SeverityLevel], [CreatedBy], [UpdatedBy]) VALUES
    (N'MILD',     N'Mild',             1, N'system', N'system'),
    (N'MOD',      N'Moderate',         2, N'system', N'system'),
    (N'SEVERE',   N'Severe',           3, N'system', N'system'),
    (N'LIFETHREAT', N'Life-Threatening', 4, N'system', N'system');
GO

-- ============================================================
-- SEED: InsuranceProvider
-- ============================================================
INSERT INTO [dbo].[InsuranceProvider] ([ProviderName], [ProviderCode], [ContactPhone], [ContactEmail], [IsActive], [CreatedBy], [UpdatedBy]) VALUES
    (N'Blue Cross Blue Shield',  N'BCBS',    N'+1-800-262-2583', N'claims@bcbs.com',      1, N'system', N'system'),
    (N'Aetna',                   N'AETNA',   N'+1-800-872-3862', N'claims@aetna.com',     1, N'system', N'system'),
    (N'UnitedHealthcare',        N'UHC',     N'+1-877-844-4999', N'claims@uhc.com',       1, N'system', N'system'),
    (N'Cigna',                   N'CIGNA',   N'+1-800-997-1654', N'claims@cigna.com',     1, N'system', N'system'),
    (N'Humana',                  N'HUMANA',  N'+1-800-486-2620', N'claims@humana.com',    1, N'system', N'system'),
    (N'Medicare',                N'MEDICARE',N'+1-800-633-4227', N'info@medicare.gov',    1, N'system', N'system'),
    (N'Medicaid',                N'MEDICAID',N'+1-877-267-2323', N'info@medicaid.gov',    1, N'system', N'system');
GO

-- ============================================================
-- SEED: Medications (common medications)
-- ============================================================
INSERT INTO [dbo].[Medication] ([MedicationName], [GenericName], [NdcCode], [DrugClass], [CreatedBy], [UpdatedBy]) VALUES
    (N'Lisinopril 10mg',     N'Lisinopril',    N'0071-0553-23', N'ACE Inhibitor',             N'system', N'system'),
    (N'Metformin 500mg',     N'Metformin',     N'0378-4175-05', N'Biguanide / Antidiabetic',  N'system', N'system'),
    (N'Atorvastatin 20mg',   N'Atorvastatin',  N'0071-0156-23', N'Statin',                    N'system', N'system'),
    (N'Amlodipine 5mg',      N'Amlodipine',    N'0069-1520-66', N'Calcium Channel Blocker',   N'system', N'system'),
    (N'Omeprazole 20mg',     N'Omeprazole',    N'0093-7344-56', N'Proton Pump Inhibitor',     N'system', N'system'),
    (N'Levothyroxine 50mcg', N'Levothyroxine', N'0074-9296-13', N'Thyroid Hormone',           N'system', N'system'),
    (N'Amoxicillin 500mg',   N'Amoxicillin',   N'0093-4155-05', N'Penicillin Antibiotic',     N'system', N'system'),
    (N'Metoprolol 25mg',     N'Metoprolol',    N'0378-5075-01', N'Beta Blocker',               N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Patients
-- UserId values are illustrative (must match AuthDB Users in production)
-- ============================================================
DECLARE @GenderMaleId    UNIQUEIDENTIFIER = (SELECT [GenderId] FROM [dbo].[Gender] WHERE [GenderCode] = N'M');
DECLARE @GenderFemaleId  UNIQUEIDENTIFIER = (SELECT [GenderId] FROM [dbo].[Gender] WHERE [GenderCode] = N'F');
DECLARE @BloodOPlusId    UNIQUEIDENTIFIER = (SELECT [BloodTypeId] FROM [dbo].[BloodType] WHERE [BloodTypeCode] = N'O+');
DECLARE @BloodANegId     UNIQUEIDENTIFIER = (SELECT [BloodTypeId] FROM [dbo].[BloodType] WHERE [BloodTypeCode] = N'A-');
DECLARE @MarriedId       UNIQUEIDENTIFIER = (SELECT [MaritalStatusId] FROM [dbo].[MaritalStatus] WHERE [StatusCode] = N'M');
DECLARE @SingleId        UNIQUEIDENTIFIER = (SELECT [MaritalStatusId] FROM [dbo].[MaritalStatus] WHERE [StatusCode] = N'S');

DECLARE @Patient1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Patient2Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Patient3Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[Patient]
    ([PatientId], [UserId], [PatientNumber], [FirstName], [LastName], [DateOfBirth],
     [GenderId], [MaritalStatusId], [BloodTypeId],
     [PrimaryPhone], [Email], [AddressLine1], [City], [State], [PostalCode], [Country],
     [CreatedBy], [UpdatedBy])
VALUES
    (@Patient1Id, NEWID(), N'MRN-000001', N'John',   N'Doe',     N'1985-03-15',
     @GenderMaleId,   @MarriedId, @BloodOPlusId,
     N'+1-555-0201', N'john.doe@email.com',   N'123 Main St',    N'New York',    N'NY', N'10001', N'United States', N'system', N'system'),

    (@Patient2Id, NEWID(), N'MRN-000002', N'Jane',   N'Doe',     N'1990-07-22',
     @GenderFemaleId, @SingleId,  @BloodANegId,
     N'+1-555-0202', N'jane.doe@email.com',   N'456 Oak Avenue',  N'Los Angeles', N'CA', N'90001', N'United States', N'system', N'system'),

    (@Patient3Id, NEWID(), N'MRN-000003', N'Robert', N'Johnson', N'1960-11-08',
     @GenderMaleId,   @MarriedId, @BloodOPlusId,
     N'+1-555-0203', N'robert.j@email.com',  N'789 Pine Road',   N'Chicago',     N'IL', N'60601', N'United States', N'system', N'system');
GO

-- ============================================================
-- SEED: Emergency Contacts
-- ============================================================
INSERT INTO [dbo].[EmergencyContact]
    ([PatientId], [FirstName], [LastName], [Relationship], [PrimaryPhone], [IsPrimary], [Priority], [CreatedBy], [UpdatedBy])
SELECT p.[PatientId],
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'Jane'
        WHEN N'MRN-000002' THEN N'Mark'
        WHEN N'MRN-000003' THEN N'Susan'
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'Doe'
        WHEN N'MRN-000002' THEN N'Wilson'
        WHEN N'MRN-000003' THEN N'Johnson'
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'Spouse'
        WHEN N'MRN-000002' THEN N'Parent'
        WHEN N'MRN-000003' THEN N'Spouse'
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'+1-555-0210'
        WHEN N'MRN-000002' THEN N'+1-555-0211'
        WHEN N'MRN-000003' THEN N'+1-555-0212'
    END,
    1, 1, N'system', N'system'
FROM [dbo].[Patient] p
WHERE p.[PatientNumber] IN (N'MRN-000001', N'MRN-000002', N'MRN-000003');
GO

-- ============================================================
-- SEED: Patient Insurance
-- ============================================================
INSERT INTO [dbo].[PatientInsurance]
    ([PatientId], [InsuranceProviderId], [PolicyNumber], [GroupNumber], [PlanName],
     [PolicyHolderName], [Relationship], [EffectiveDate], [ExpiryDate],
     [CopayAmount], [DeductibleAmount], [CoInsurancePercent], [IsPrimary], [IsActive],
     [CreatedBy], [UpdatedBy])
SELECT
    p.[PatientId],
    ip.[InsuranceProviderId],
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'BCB-9912345'
        WHEN N'MRN-000002' THEN N'AET-4456789'
        WHEN N'MRN-000003' THEN N'MCR-0012345'
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'GRP-100'
        WHEN N'MRN-000002' THEN N'GRP-200'
        WHEN N'MRN-000003' THEN NULL
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'Blue Choice PPO'
        WHEN N'MRN-000002' THEN N'Aetna Open Access'
        WHEN N'MRN-000003' THEN N'Medicare Part B'
    END,
    p.[FirstName] + N' ' + p.[LastName],
    N'Self',
    N'2025-01-01',
    N'2025-12-31',
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN 25.00
        WHEN N'MRN-000002' THEN 30.00
        WHEN N'MRN-000003' THEN 0.00
    END,
    CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN 1000.00
        WHEN N'MRN-000002' THEN 1500.00
        WHEN N'MRN-000003' THEN 0.00
    END,
    20.00, 1, 1, N'system', N'system'
FROM [dbo].[Patient] p
CROSS APPLY (
    SELECT TOP 1 ip2.[InsuranceProviderId]
    FROM [dbo].[InsuranceProvider] ip2
    WHERE ip2.[ProviderCode] = CASE p.[PatientNumber]
        WHEN N'MRN-000001' THEN N'BCBS'
        WHEN N'MRN-000002' THEN N'AETNA'
        WHEN N'MRN-000003' THEN N'MEDICARE'
    END
) ip
WHERE p.[PatientNumber] IN (N'MRN-000001', N'MRN-000002', N'MRN-000003');
GO

-- ============================================================
-- SEED: Patient Allergies
-- ============================================================
DECLARE @DrugTypeId     UNIQUEIDENTIFIER = (SELECT [AllergyTypeId] FROM [dbo].[AllergyType] WHERE [TypeCode] = N'DRUG');
DECLARE @FoodTypeId     UNIQUEIDENTIFIER = (SELECT [AllergyTypeId] FROM [dbo].[AllergyType] WHERE [TypeCode] = N'FOOD');
DECLARE @SevereId       UNIQUEIDENTIFIER = (SELECT [AllergySeverityId] FROM [dbo].[AllergySeverity] WHERE [SeverityCode] = N'SEVERE');
DECLARE @ModerateId     UNIQUEIDENTIFIER = (SELECT [AllergySeverityId] FROM [dbo].[AllergySeverity] WHERE [SeverityCode] = N'MOD');
DECLARE @P1Id           UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000001');
DECLARE @P2Id           UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000002');

INSERT INTO [dbo].[PatientAllergy]
    ([PatientId], [AllergyTypeId], [AllergySeverityId], [AllergenName], [ReactionDescription],
     [OnsetDate], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@P1Id, @DrugTypeId, @SevereId,   N'Penicillin', N'Anaphylaxis, urticaria', N'2010-05-01', 1, N'system', N'system'),
    (@P2Id, @FoodTypeId, @ModerateId, N'Peanuts',    N'Hives, throat swelling',  N'2005-08-15', 1, N'system', N'system');
GO

-- ============================================================
-- SEED: Medical History
-- ============================================================
DECLARE @P3Id UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000003');
DECLARE @P1IdH UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000001');

INSERT INTO [dbo].[MedicalHistory]
    ([PatientId], [IcdCode], [DiagnosisName], [DiagnosisDate], [IsChronic], [IsResolved], [CreatedBy], [UpdatedBy])
VALUES
    (@P1IdH, N'I10',   N'Essential (primary) hypertension',          N'2018-03-10', 1, 0, N'system', N'system'),
    (@P3Id,  N'E11.9', N'Type 2 diabetes mellitus without complications', N'2015-06-20', 1, 0, N'system', N'system'),
    (@P3Id,  N'I25.10',N'Atherosclerotic heart disease',              N'2019-11-05', 1, 0, N'system', N'system');
GO

-- ============================================================
-- SEED: Patient Vitals
-- ============================================================
DECLARE @P1V UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000001');
DECLARE @P3V UNIQUEIDENTIFIER = (SELECT [PatientId] FROM [dbo].[Patient] WHERE [PatientNumber] = N'MRN-000003');

INSERT INTO [dbo].[VitalSign]
    ([PatientId], [RecordedAt], [RecordedBy],
     [HeightCm], [WeightKg], [BmiValue], [TemperatureCelsius],
     [BloodPressureSystolic], [BloodPressureDiastolic],
     [HeartRateBpm], [OxygenSaturationPct], [CreatedBy], [UpdatedBy])
VALUES
    (@P1V, N'2026-07-10 09:00:00', N'nurse.williams',
     178.0, 82.5, 26.0, 36.8, 128, 82, 72, 98.5, N'system', N'system'),
    (@P3V, N'2026-07-15 10:30:00', N'nurse.williams',
     172.0, 91.0, 30.8, 37.1, 145, 92, 88, 97.0, N'system', N'system');
GO

PRINT 'PatientDB seed data inserted successfully.';
GO
