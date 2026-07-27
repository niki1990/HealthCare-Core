-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Doctor / Provider Management
-- Database:     DoctorDB
-- Script:       04_SeedData.sql
-- Description:  Seeds all lookup tables and inserts sample
--               doctor profiles with specialties, departments,
--               qualifications, schedules, and availability.
-- ============================================================

USE [DoctorDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: Specialty
-- ============================================================
INSERT INTO [dbo].[Specialty] ([SpecialtyCode], [SpecialtyName], [Description], [IsActive], [CreatedBy], [UpdatedBy]) VALUES
    (N'CARDIO',   N'Cardiology',              N'Heart and cardiovascular system',           1, N'system', N'system'),
    (N'NEURO',    N'Neurology',               N'Brain and nervous system disorders',        1, N'system', N'system'),
    (N'ORTHO',    N'Orthopedics',             N'Bones, joints, and musculoskeletal system', 1, N'system', N'system'),
    (N'PEDS',     N'Pediatrics',              N'Medical care for infants and children',     1, N'system', N'system'),
    (N'DERM',     N'Dermatology',             N'Skin, hair, and nail conditions',           1, N'system', N'system'),
    (N'GYNE',     N'Gynecology',              N'Female reproductive health',                1, N'system', N'system'),
    (N'PSYCH',    N'Psychiatry',              N'Mental health and behavioral disorders',    1, N'system', N'system'),
    (N'ENDO',     N'Endocrinology',           N'Hormones and metabolic disorders',          1, N'system', N'system'),
    (N'GASTRO',   N'Gastroenterology',        N'Digestive system and GI tract',             1, N'system', N'system'),
    (N'PULMO',    N'Pulmonology',             N'Lungs and respiratory system',              1, N'system', N'system'),
    (N'INTMED',   N'Internal Medicine',       N'General adult medicine and diagnosis',      1, N'system', N'system'),
    (N'OPHTHO',   N'Ophthalmology',           N'Eye and vision disorders',                  1, N'system', N'system'),
    (N'ENT',      N'Ear, Nose and Throat',    N'Otorhinolaryngology (ENT)',                 1, N'system', N'system'),
    (N'RADIO',    N'Radiology',               N'Medical imaging and diagnostics',           1, N'system', N'system'),
    (N'ONCO',     N'Oncology',                N'Cancer diagnosis and treatment',            1, N'system', N'system'),
    (N'NEPHRO',   N'Nephrology',              N'Kidney disease and disorders',              1, N'system', N'system'),
    (N'RHEUM',    N'Rheumatology',            N'Autoimmune and musculoskeletal disease',    1, N'system', N'system'),
    (N'GP',       N'General Practice',        N'Primary care and family medicine',          1, N'system', N'system');
GO

-- ============================================================
-- SEED: Department
-- ============================================================
INSERT INTO [dbo].[Department] ([DepartmentCode], [DepartmentName], [Location], [ContactPhone], [IsActive], [CreatedBy], [UpdatedBy]) VALUES
    (N'CARD-DEPT',  N'Cardiology Department',       N'Block A, Floor 3', N'+1-555-1100', 1, N'system', N'system'),
    (N'NEURO-DEPT', N'Neurology Department',         N'Block B, Floor 2', N'+1-555-1200', 1, N'system', N'system'),
    (N'ORTHO-DEPT', N'Orthopedics Department',       N'Block C, Floor 1', N'+1-555-1300', 1, N'system', N'system'),
    (N'PEDS-DEPT',  N'Pediatrics Department',        N'Block D, Floor 1', N'+1-555-1400', 1, N'system', N'system'),
    (N'INTMED-DEPT',N'Internal Medicine Department', N'Block A, Floor 1', N'+1-555-1500', 1, N'system', N'system'),
    (N'GYNE-DEPT',  N'Gynecology Department',        N'Block D, Floor 2', N'+1-555-1600', 1, N'system', N'system'),
    (N'PSYCH-DEPT', N'Psychiatry Department',        N'Block E, Floor 3', N'+1-555-1700', 1, N'system', N'system'),
    (N'ENDO-DEPT',  N'Endocrinology Department',     N'Block B, Floor 3', N'+1-555-1800', 1, N'system', N'system');
GO

-- ============================================================
-- SEED: QualificationType
-- ============================================================
INSERT INTO [dbo].[QualificationType] ([TypeCode], [TypeName], [Description], [CreatedBy], [UpdatedBy]) VALUES
    (N'MD',      N'Medical Degree',         N'MBBS, MD, DO or equivalent medical degree', N'system', N'system'),
    (N'BRDCERT', N'Board Certification',    N'Specialty board certification',              N'system', N'system'),
    (N'FELLOW',  N'Fellowship',             N'Post-residency subspecialty fellowship',     N'system', N'system'),
    (N'RESDCY',  N'Residency',              N'Completed residency program',               N'system', N'system'),
    (N'LICENSE', N'Medical License',        N'State or national medical license',         N'system', N'system'),
    (N'CERTIF',  N'Continuing Education',   N'CME certificate or short course',           N'system', N'system'),
    (N'PHD',     N'Doctorate',              N'PhD or equivalent research doctorate',      N'system', N'system');
GO

-- ============================================================
-- SEED: LeaveType
-- ============================================================
INSERT INTO [dbo].[LeaveType] ([TypeCode], [TypeName], [IsPaid], [CreatedBy], [UpdatedBy]) VALUES
    (N'ANNUAL',   N'Annual Leave',        1, N'system', N'system'),
    (N'SICK',     N'Sick Leave',          1, N'system', N'system'),
    (N'EMERG',    N'Emergency Leave',     1, N'system', N'system'),
    (N'CONF',     N'Conference/Training', 1, N'system', N'system'),
    (N'MATPAT',   N'Maternity/Paternity', 1, N'system', N'system'),
    (N'UNPAID',   N'Unpaid Leave',        0, N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Doctors
-- ============================================================
DECLARE @CardioSpecId  UNIQUEIDENTIFIER = (SELECT [SpecialtyId] FROM [dbo].[Specialty] WHERE [SpecialtyCode] = N'CARDIO');
DECLARE @NeuroSpecId   UNIQUEIDENTIFIER = (SELECT [SpecialtyId] FROM [dbo].[Specialty] WHERE [SpecialtyCode] = N'NEURO');
DECLARE @IntMedSpecId  UNIQUEIDENTIFIER = (SELECT [SpecialtyId] FROM [dbo].[Specialty] WHERE [SpecialtyCode] = N'INTMED');
DECLARE @GpSpecId      UNIQUEIDENTIFIER = (SELECT [SpecialtyId] FROM [dbo].[Specialty] WHERE [SpecialtyCode] = N'GP');
DECLARE @PedsSpecId    UNIQUEIDENTIFIER = (SELECT [SpecialtyId] FROM [dbo].[Specialty] WHERE [SpecialtyCode] = N'PEDS');

DECLARE @CardDeptId    UNIQUEIDENTIFIER = (SELECT [DepartmentId] FROM [dbo].[Department] WHERE [DepartmentCode] = N'CARD-DEPT');
DECLARE @NeuroDeptId   UNIQUEIDENTIFIER = (SELECT [DepartmentId] FROM [dbo].[Department] WHERE [DepartmentCode] = N'NEURO-DEPT');
DECLARE @IntMedDeptId  UNIQUEIDENTIFIER = (SELECT [DepartmentId] FROM [dbo].[Department] WHERE [DepartmentCode] = N'INTMED-DEPT');
DECLARE @PedsDeptId    UNIQUEIDENTIFIER = (SELECT [DepartmentId] FROM [dbo].[Department] WHERE [DepartmentCode] = N'PEDS-DEPT');

DECLARE @Doctor1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Doctor2Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Doctor3Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Doctor4Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[Doctor]
    ([DoctorId], [UserId], [DoctorNumber], [FirstName], [LastName], [Title], [Suffix],
     [DepartmentId], [PrimarySpecialtyId],
     [LicenseNumber], [LicenseState], [LicenseExpiryDate], [NpiNumber],
     [PrimaryPhone], [Email], [YearsOfExperience],
     [ConsultationFee], [FollowUpFee], [IsActive], [IsAcceptingPatients], [JoinDate],
     [CreatedBy], [UpdatedBy])
VALUES
    (@Doctor1Id, NEWID(), N'DOC-000001', N'James',   N'Smith',    N'Dr.', N'MD, FACC',
     @CardDeptId,   @CardioSpecId,
     N'NY-MED-12345', N'New York',     N'2027-12-31', N'1234567890',
     N'+1-555-0101', N'dr.smith@healthcare.com',    18, 250.00, 150.00, 1, 1, N'2008-09-01',
     N'system', N'system'),

    (@Doctor2Id, NEWID(), N'DOC-000002', N'Emily',   N'Johnson',  N'Dr.', N'MD, FAAN',
     @NeuroDeptId,  @NeuroSpecId,
     N'CA-MED-67890', N'California',   N'2026-06-30', N'0987654321',
     N'+1-555-0102', N'dr.johnson@healthcare.com',  12, 300.00, 175.00, 1, 1, N'2014-01-15',
     N'system', N'system'),

    (@Doctor3Id, NEWID(), N'DOC-000003', N'Michael', N'Williams', N'Dr.', N'MD',
     @IntMedDeptId, @IntMedSpecId,
     N'TX-MED-11223', N'Texas',        N'2028-03-31', N'1122334455',
     N'+1-555-0103', N'dr.williams@healthcare.com', 10, 200.00, 120.00, 1, 1, N'2016-07-01',
     N'system', N'system'),

    (@Doctor4Id, NEWID(), N'DOC-000004', N'Sarah',   N'Martinez', N'Dr.', N'MD, FAAP',
     @PedsDeptId,   @PedsSpecId,
     N'FL-MED-44556', N'Florida',      N'2027-09-30', N'5544332211',
     N'+1-555-0104', N'dr.martinez@healthcare.com', 8,  180.00, 100.00, 1, 1, N'2018-03-20',
     N'system', N'system');
GO

-- ============================================================
-- SEED: Doctor Qualifications
-- ============================================================
DECLARE @MdTypeId   UNIQUEIDENTIFIER = (SELECT [QualificationTypeId] FROM [dbo].[QualificationType] WHERE [TypeCode] = N'MD');
DECLARE @BrdTypeId  UNIQUEIDENTIFIER = (SELECT [QualificationTypeId] FROM [dbo].[QualificationType] WHERE [TypeCode] = N'BRDCERT');
DECLARE @D1Id       UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000001');
DECLARE @D2Id       UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000002');

INSERT INTO [dbo].[DoctorQualification]
    ([DoctorId], [QualificationTypeId], [QualificationName], [IssuingInstitution],
     [IssuingCountry], [AwardedDate], [IsVerified], [VerifiedDate], [CreatedBy], [UpdatedBy])
VALUES
    (@D1Id, @MdTypeId,  N'Doctor of Medicine (MD)',              N'Johns Hopkins University',  N'USA', N'2006-05-15', 1, N'2008-08-01', N'system', N'system'),
    (@D1Id, @BrdTypeId, N'Board Certified in Cardiology',        N'American Board of Cardiology', N'USA', N'2010-11-01', 1, N'2011-01-01', N'system', N'system'),
    (@D2Id, @MdTypeId,  N'Doctor of Medicine (MD)',              N'Stanford University',        N'USA', N'2012-05-20', 1, N'2014-01-01', N'system', N'system'),
    (@D2Id, @BrdTypeId, N'Board Certified in Neurology',         N'American Board of Psychiatry and Neurology', N'USA', N'2016-09-15', 1, N'2016-10-01', N'system', N'system');
GO

-- ============================================================
-- SEED: Work Schedules (Monday-Friday morning clinic)
-- ============================================================
DECLARE @Sched1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Sched2Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Sched3Id UNIQUEIDENTIFIER = NEWID();

DECLARE @Doc1 UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000001');
DECLARE @Doc2 UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000002');
DECLARE @Doc3 UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000003');

INSERT INTO [dbo].[WorkSchedule]
    ([WorkScheduleId], [DoctorId], [ScheduleName], [EffectiveFrom], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@Sched1Id, @Doc1, N'Morning OPD Clinic',  N'2026-01-01', 1, N'system', N'system'),
    (@Sched2Id, @Doc2, N'Morning Neuro Clinic', N'2026-01-01', 1, N'system', N'system'),
    (@Sched3Id, @Doc3, N'General Clinic',       N'2026-01-01', 1, N'system', N'system');
GO

-- ============================================================
-- SEED: Work Schedule Days (Mon-Fri, 08:00-16:00, 30-min slots)
-- ============================================================
DECLARE @S1 UNIQUEIDENTIFIER = (SELECT [WorkScheduleId] FROM [dbo].[WorkSchedule] WHERE [ScheduleName] = N'Morning OPD Clinic');
DECLARE @S2 UNIQUEIDENTIFIER = (SELECT [WorkScheduleId] FROM [dbo].[WorkSchedule] WHERE [ScheduleName] = N'Morning Neuro Clinic');
DECLARE @S3 UNIQUEIDENTIFIER = (SELECT [WorkScheduleId] FROM [dbo].[WorkSchedule] WHERE [ScheduleName] = N'General Clinic');

INSERT INTO [dbo].[WorkScheduleDay]
    ([WorkScheduleId], [DayOfWeek], [StartTime], [EndTime], [SlotDurationMinutes], [MaxAppointmentsPerSlot], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    -- Dr. Smith: Mon-Thu 08:00-16:00, Fri 08:00-13:00
    (@S1, 1, N'08:00', N'16:00', 30, 1, 1, N'system', N'system'),
    (@S1, 2, N'08:00', N'16:00', 30, 1, 1, N'system', N'system'),
    (@S1, 3, N'08:00', N'16:00', 30, 1, 1, N'system', N'system'),
    (@S1, 4, N'08:00', N'16:00', 30, 1, 1, N'system', N'system'),
    (@S1, 5, N'08:00', N'13:00', 30, 1, 1, N'system', N'system'),
    -- Dr. Johnson: Mon-Fri 09:00-17:00
    (@S2, 1, N'09:00', N'17:00', 30, 1, 1, N'system', N'system'),
    (@S2, 2, N'09:00', N'17:00', 30, 1, 1, N'system', N'system'),
    (@S2, 3, N'09:00', N'17:00', 30, 1, 1, N'system', N'system'),
    (@S2, 4, N'09:00', N'17:00', 30, 1, 1, N'system', N'system'),
    (@S2, 5, N'09:00', N'17:00', 30, 1, 1, N'system', N'system'),
    -- Dr. Williams: Mon-Fri 08:00-15:00
    (@S3, 1, N'08:00', N'15:00', 30, 1, 1, N'system', N'system'),
    (@S3, 2, N'08:00', N'15:00', 30, 1, 1, N'system', N'system'),
    (@S3, 3, N'08:00', N'15:00', 30, 1, 1, N'system', N'system'),
    (@S3, 4, N'08:00', N'15:00', 30, 1, 1, N'system', N'system'),
    (@S3, 5, N'08:00', N'15:00', 30, 1, 1, N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Availability Slots (one day each for demo)
-- ============================================================
DECLARE @DocS1  UNIQUEIDENTIFIER = (SELECT [DoctorId] FROM [dbo].[Doctor] WHERE [DoctorNumber] = N'DOC-000001');
DECLARE @SchedS1 UNIQUEIDENTIFIER = (SELECT [WorkScheduleId] FROM [dbo].[WorkSchedule] WHERE [DoctorId] = @DocS1);

INSERT INTO [dbo].[AvailabilitySlot]
    ([DoctorId], [WorkScheduleId], [SlotDate], [StartTime], [EndTime], [MaxCapacity], [BookedCount], [SlotStatus], [CreatedBy], [UpdatedBy])
VALUES
    (@DocS1, @SchedS1, N'2026-08-04', N'08:00', N'08:30', 1, 0, N'Available', N'system', N'system'),
    (@DocS1, @SchedS1, N'2026-08-04', N'08:30', N'09:00', 1, 1, N'Booked',    N'system', N'system'),
    (@DocS1, @SchedS1, N'2026-08-04', N'09:00', N'09:30', 1, 0, N'Available', N'system', N'system'),
    (@DocS1, @SchedS1, N'2026-08-04', N'09:30', N'10:00', 1, 0, N'Available', N'system', N'system'),
    (@DocS1, @SchedS1, N'2026-08-04', N'10:00', N'10:30', 1, 0, N'Blocked',   N'system', N'system'),
    (@DocS1, @SchedS1, N'2026-08-04', N'10:30', N'11:00', 1, 0, N'Available', N'system', N'system');
GO

PRINT 'DoctorDB seed data inserted successfully.';
GO
