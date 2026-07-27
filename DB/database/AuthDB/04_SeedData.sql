-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Authentication & Authorization
-- Database:     AuthDB
-- Script:       04_SeedData.sql
-- Description:  Seeds lookup data (roles, permissions) and
--               sample test users for all system roles.
--               Passwords are bcrypt hashes of 'Test@1234!'
-- ============================================================

USE [AuthDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: Roles
-- ============================================================
INSERT INTO [dbo].[Role] ([RoleName], [Description], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (N'SystemAdmin',   N'Full system administration access',                    1, N'system', N'system'),
    (N'Doctor',        N'Licensed physician providing medical services',        1, N'system', N'system'),
    (N'Patient',       N'Registered patient receiving healthcare services',     1, N'system', N'system'),
    (N'Receptionist',  N'Front-desk staff managing appointments',               1, N'system', N'system'),
    (N'Nurse',         N'Clinical nurse assisting physicians',                  1, N'system', N'system'),
    (N'BillingStaff',  N'Finance staff managing billing and payments',          1, N'system', N'system'),
    (N'Pharmacist',    N'Pharmacist managing medication dispensing',            1, N'system', N'system'),
    (N'LabTechnician', N'Laboratory technician managing diagnostic tests',      1, N'system', N'system');
GO

-- ============================================================
-- SEED: Permissions
-- ============================================================
INSERT INTO [dbo].[Permission] ([PermissionKey], [Category], [Description], [CreatedBy], [UpdatedBy])
VALUES
    -- Patient permissions
    (N'patient:read',          N'Patient',      N'View patient records',                   N'system', N'system'),
    (N'patient:create',        N'Patient',      N'Create new patient records',             N'system', N'system'),
    (N'patient:update',        N'Patient',      N'Update patient records',                 N'system', N'system'),
    (N'patient:delete',        N'Patient',      N'Soft-delete patient records',            N'system', N'system'),
    -- Appointment permissions
    (N'appointment:read',      N'Appointment',  N'View appointments',                      N'system', N'system'),
    (N'appointment:create',    N'Appointment',  N'Create new appointments',                N'system', N'system'),
    (N'appointment:update',    N'Appointment',  N'Update appointment details',             N'system', N'system'),
    (N'appointment:cancel',    N'Appointment',  N'Cancel appointments',                    N'system', N'system'),
    -- Doctor permissions
    (N'doctor:read',           N'Doctor',       N'View doctor profiles',                   N'system', N'system'),
    (N'doctor:create',         N'Doctor',       N'Create doctor profiles',                 N'system', N'system'),
    (N'doctor:update',         N'Doctor',       N'Update doctor profiles',                 N'system', N'system'),
    -- Billing permissions
    (N'billing:read',          N'Billing',      N'View billing records',                   N'system', N'system'),
    (N'billing:create',        N'Billing',      N'Create invoices',                        N'system', N'system'),
    (N'billing:process',       N'Billing',      N'Process payments',                       N'system', N'system'),
    (N'billing:refund',        N'Billing',      N'Issue refunds',                          N'system', N'system'),
    -- User management permissions
    (N'user:read',             N'User',         N'View user accounts',                     N'system', N'system'),
    (N'user:create',           N'User',         N'Create user accounts',                   N'system', N'system'),
    (N'user:update',           N'User',         N'Update user accounts',                   N'system', N'system'),
    (N'user:delete',           N'User',         N'Soft-delete user accounts',              N'system', N'system'),
    (N'user:lock',             N'User',         N'Lock/unlock user accounts',              N'system', N'system'),
    -- Report permissions
    (N'report:read',           N'Report',       N'View reports',                           N'system', N'system'),
    (N'report:export',         N'Report',       N'Export reports',                         N'system', N'system'),
    -- Notification permissions
    (N'notification:read',     N'Notification', N'View notifications',                     N'system', N'system'),
    (N'notification:manage',   N'Notification', N'Manage notification settings',           N'system', N'system');
GO

-- ============================================================
-- SEED: RolePermissions - SystemAdmin gets everything
-- ============================================================
DECLARE @AdminRoleId    UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'SystemAdmin');
DECLARE @DoctorRoleId   UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'Doctor');
DECLARE @PatientRoleId  UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'Patient');
DECLARE @ReceptRoleId   UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'Receptionist');
DECLARE @BillingRoleId  UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'BillingStaff');
DECLARE @NurseRoleId    UNIQUEIDENTIFIER = (SELECT [RoleId] FROM [dbo].[Role] WHERE [RoleName] = N'Nurse');

-- SystemAdmin: all permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @AdminRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [IsDeleted] = 0;

-- Doctor permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @DoctorRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [PermissionKey] IN (
    N'patient:read', N'patient:update',
    N'appointment:read', N'appointment:update', N'appointment:cancel',
    N'doctor:read', N'doctor:update',
    N'report:read', N'notification:read'
);

-- Patient permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @PatientRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [PermissionKey] IN (
    N'appointment:read', N'appointment:create', N'appointment:cancel',
    N'doctor:read',
    N'billing:read',
    N'notification:read', N'notification:manage'
);

-- Receptionist permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @ReceptRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [PermissionKey] IN (
    N'patient:read', N'patient:create', N'patient:update',
    N'appointment:read', N'appointment:create', N'appointment:update', N'appointment:cancel',
    N'doctor:read',
    N'notification:read'
);

-- BillingStaff permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @BillingRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [PermissionKey] IN (
    N'patient:read',
    N'appointment:read',
    N'billing:read', N'billing:create', N'billing:process', N'billing:refund',
    N'report:read', N'report:export'
);

-- Nurse permissions
INSERT INTO [dbo].[RolePermission] ([RoleId], [PermissionId], [CreatedBy], [UpdatedBy])
SELECT @NurseRoleId, [PermissionId], N'system', N'system'
FROM [dbo].[Permission]
WHERE [PermissionKey] IN (
    N'patient:read', N'patient:update',
    N'appointment:read', N'appointment:update',
    N'doctor:read',
    N'notification:read'
);
GO

-- ============================================================
-- SEED: Sample Users (passwords are PBKDF2-SHA256 hash of 'Test@1234!')
-- Salt and Hash generated using PasswordHasher service (HMACSHA256, 100k iterations)
-- ============================================================

-- System Admin User
DECLARE @AdminUserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@AdminUserId, N'admin', N'admin@healthcare.com', N'ADMIN@HEALTHCARE.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'System', N'Administrator', N'+1-555-0100', 1, 1, 1, N'system', N'system');

-- Assign Admin Role
INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @AdminUserId, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'SystemAdmin';

-- Doctor User 1
DECLARE @Doctor1Id UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@Doctor1Id, N'dr.smith', N'dr.smith@healthcare.com', N'DR.SMITH@HEALTHCARE.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'James', N'Smith', N'+1-555-0101', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @Doctor1Id, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'Doctor';

-- Doctor User 2
DECLARE @Doctor2Id UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@Doctor2Id, N'dr.johnson', N'dr.johnson@healthcare.com', N'DR.JOHNSON@HEALTHCARE.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'Emily', N'Johnson', N'+1-555-0102', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @Doctor2Id, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'Doctor';

-- Patient User 1
DECLARE @Patient1Id UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@Patient1Id, N'john.doe', N'john.doe@email.com', N'JOHN.DOE@EMAIL.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'John', N'Doe', N'+1-555-0201', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @Patient1Id, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'Patient';

-- Patient User 2
DECLARE @Patient2Id UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@Patient2Id, N'jane.doe', N'jane.doe@email.com', N'JANE.DOE@EMAIL.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'Jane', N'Doe', N'+1-555-0202', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @Patient2Id, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'Patient';

-- Receptionist User
DECLARE @ReceptId UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@ReceptId, N'receptionist1', N'receptionist@healthcare.com', N'RECEPTIONIST@HEALTHCARE.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'Sarah', N'Williams', N'+1-555-0301', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @ReceptId, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'Receptionist';

-- BillingStaff User
DECLARE @BillingUserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO [dbo].[User]
    ([UserId], [Username], [Email], [NormalizedEmail], [PasswordHash], [PasswordSalt],
     [FirstName], [LastName], [PhoneNumber], [PhoneNumberConfirmed],
     [EmailConfirmed], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (@BillingUserId, N'billing1', N'billing@healthcare.com', N'BILLING@HEALTHCARE.COM',
     N'TxFShpyxM3Fh4iCUVXbJN4d0+M9P1weNYlECRLKVIoLuC168B5KPAlK1/gkGufcRK5wwCo6KOemqdfiPkfQfew==',
     N'yq+KOq5sYW4WlgXxoKoVAQweKTuanbAOsGcSairjlRU=',
     N'Michael', N'Brown', N'+1-555-0401', 1, 1, 1, N'system', N'system');

INSERT INTO [dbo].[UserRole] ([UserId], [RoleId], [CreatedBy], [UpdatedBy])
SELECT @BillingUserId, [RoleId], N'system', N'system'
FROM [dbo].[Role] WHERE [RoleName] = N'BillingStaff';

PRINT 'AuthDB seed data inserted successfully.';
GO
