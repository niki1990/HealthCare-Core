-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Audit Logging
-- Database:     AuditDB
-- Script:       04_SeedData.sql
-- Description:  Seeds lookup tables (services, actions) and
--               inserts representative sample records across
--               all audit log tables covering multiple
--               security events, data access, and API calls.
-- ============================================================

USE [AuditDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: AuditService
-- ============================================================
INSERT INTO [dbo].[AuditService] ([ServiceCode], [ServiceName], [Description], [IsActive], [CreatedBy])
VALUES
    (N'AUTH',         N'Authentication Service',   N'AuthDB microservice - users, roles, tokens',      1, N'system'),
    (N'PATIENT',      N'Patient Service',           N'PatientDB microservice - patient records & PHI',  1, N'system'),
    (N'DOCTOR',       N'Doctor Service',            N'DoctorDB microservice - provider management',     1, N'system'),
    (N'APPOINTMENT',  N'Appointment Service',       N'AppointmentDB microservice - scheduling',         1, N'system'),
    (N'BILLING',      N'Billing Service',           N'BillingDB microservice - invoices & payments',    1, N'system'),
    (N'NOTIFICATION', N'Notification Service',      N'NotificationDB microservice - communications',    1, N'system'),
    (N'AUDIT',        N'Audit Service',             N'AuditDB microservice - this service',             1, N'system'),
    (N'GATEWAY',      N'API Gateway',               N'Centralized API gateway / reverse proxy',         1, N'system');
GO

-- ============================================================
-- SEED: AuditAction
-- ============================================================
INSERT INTO [dbo].[AuditAction] ([ActionCode], [ActionName], [Category], [Description], [CreatedBy])
VALUES
    -- Data Change actions
    (N'CREATE',           N'Create Record',           N'DataChange', N'New entity created',                            N'system'),
    (N'UPDATE',           N'Update Record',           N'DataChange', N'Existing entity updated',                       N'system'),
    (N'DELETE',           N'Soft Delete',             N'DataChange', N'Entity soft-deleted (IsDeleted=1)',              N'system'),
    (N'RESTORE',          N'Restore Record',          N'DataChange', N'Soft-deleted entity restored',                  N'system'),
    (N'BULK_UPDATE',      N'Bulk Update',             N'DataChange', N'Multiple records updated in batch',             N'system'),
    (N'STATUS_CHANGE',    N'Status Change',           N'DataChange', N'Entity status transitioned',                    N'system'),
    -- Security actions
    (N'LOGIN',            N'User Login',              N'Security',   N'User authenticated successfully',               N'system'),
    (N'LOGOUT',           N'User Logout',             N'Security',   N'User session terminated',                       N'system'),
    (N'LOGIN_FAILED',     N'Login Failed',            N'Security',   N'Authentication attempt failed',                 N'system'),
    (N'PASSWORD_CHANGED', N'Password Changed',        N'Security',   N'User changed their password',                   N'system'),
    (N'PASSWORD_RESET',   N'Password Reset',          N'Security',   N'Admin or self-service password reset',          N'system'),
    (N'MFA_ENABLED',      N'MFA Enabled',             N'Security',   N'Multi-factor authentication enabled',           N'system'),
    (N'MFA_DISABLED',     N'MFA Disabled',            N'Security',   N'Multi-factor authentication disabled',          N'system'),
    (N'ROLE_ASSIGNED',    N'Role Assigned',           N'Security',   N'Role assigned to user',                         N'system'),
    (N'ROLE_REVOKED',     N'Role Revoked',            N'Security',   N'Role removed from user',                        N'system'),
    (N'ACCOUNT_LOCKED',   N'Account Locked',          N'Security',   N'Account locked due to failed attempts',         N'system'),
    (N'ACCOUNT_UNLOCKED', N'Account Unlocked',        N'Security',   N'Account unlocked by admin',                     N'system'),
    (N'TOKEN_REVOKED',    N'Token Revoked',           N'Security',   N'Refresh or access token manually revoked',      N'system'),
    -- Access actions
    (N'READ',             N'Read Record',             N'Access',     N'Entity data read/viewed',                       N'system'),
    (N'SEARCH',           N'Search',                  N'Access',     N'Search query executed',                         N'system'),
    (N'EXPORT',           N'Data Export',             N'Access',     N'Data exported to file',                         N'system'),
    (N'PRINT',            N'Print/Download',          N'Access',     N'Record printed or downloaded',                  N'system'),
    (N'EMERGENCY_ACCESS', N'Emergency Access',        N'Access',     N'PHI accessed under emergency override',         N'system'),
    -- System actions
    (N'JOB_STARTED',      N'Scheduled Job Started',   N'System',     N'Background job/task initiated',                 N'system'),
    (N'JOB_COMPLETED',    N'Scheduled Job Completed', N'System',     N'Background job/task completed successfully',    N'system'),
    (N'JOB_FAILED',       N'Scheduled Job Failed',    N'System',     N'Background job/task failed',                    N'system'),
    (N'CONFIG_CHANGED',   N'Configuration Changed',   N'System',     N'System configuration value modified',           N'system'),
    (N'SERVICE_STARTED',  N'Service Started',         N'System',     N'Microservice instance started',                 N'system'),
    (N'SERVICE_STOPPED',  N'Service Stopped',         N'System',     N'Microservice instance stopped',                 N'system');
GO

-- ============================================================
-- SEED: Sample AuditLog records
-- ============================================================
DECLARE @AuthSvcId    UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'AUTH');
DECLARE @PatientSvcId UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'PATIENT');
DECLARE @ApptSvcId    UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'APPOINTMENT');
DECLARE @BillSvcId    UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'BILLING');

DECLARE @ActCreate       UNIQUEIDENTIFIER = (SELECT [AuditActionId] FROM [dbo].[AuditAction] WHERE [ActionCode] = N'CREATE');
DECLARE @ActUpdate       UNIQUEIDENTIFIER = (SELECT [AuditActionId] FROM [dbo].[AuditAction] WHERE [ActionCode] = N'UPDATE');
DECLARE @ActDelete       UNIQUEIDENTIFIER = (SELECT [AuditActionId] FROM [dbo].[AuditAction] WHERE [ActionCode] = N'DELETE');
DECLARE @ActStatusChange UNIQUEIDENTIFIER = (SELECT [AuditActionId] FROM [dbo].[AuditAction] WHERE [ActionCode] = N'STATUS_CHANGE');
DECLARE @ActRead         UNIQUEIDENTIFIER = (SELECT [AuditActionId] FROM [dbo].[AuditAction] WHERE [ActionCode] = N'READ');

INSERT INTO [dbo].[AuditLog]
    ([AuditServiceId], [AuditActionId], [EntityName], [EntityId],
     [UserId], [Username], [UserRole],
     [IpAddress], [CorrelationId],
     [OldValues], [NewValues], [ChangedFields],
     [Description], [Timestamp], [IsSuccessful])
VALUES
    -- Patient created
    (@PatientSvcId, @ActCreate, N'Patient', N'MRN-000001',
     N'user-recept-001', N'receptionist1', N'Receptionist',
     N'192.168.1.45', N'corr-abc-001',
     NULL,
     N'{"PatientNumber":"MRN-000001","FirstName":"John","LastName":"Doe","DateOfBirth":"1985-03-15"}',
     N'["PatientNumber","FirstName","LastName","DateOfBirth","GenderId","PrimaryPhone","Email"]',
     N'New patient record created', N'2026-07-01 09:15:00', 1),

    -- Appointment status changed to Confirmed
    (@ApptSvcId, @ActStatusChange, N'Appointment', N'APT-000001',
     N'user-patient-001', N'john.doe', N'Patient',
     N'203.0.113.15', N'corr-def-002',
     N'{"Status":"Pending"}',
     N'{"Status":"Confirmed"}',
     N'["AppointmentStatusId"]',
     N'Patient confirmed appointment via SMS link', N'2026-07-11 09:00:00', 1),

    -- Patient record updated
    (@PatientSvcId, @ActUpdate, N'Patient', N'MRN-000001',
     N'user-recept-001', N'receptionist1', N'Receptionist',
     N'192.168.1.45', N'corr-ghi-003',
     N'{"PrimaryPhone":"+1-555-0200"}',
     N'{"PrimaryPhone":"+1-555-0201"}',
     N'["PrimaryPhone"]',
     N'Patient updated primary phone number', N'2026-07-05 14:30:00', 1),

    -- Invoice created
    (@BillSvcId, @ActCreate, N'Invoice', N'INV-2026-000001',
     N'user-billing-001', N'billing1', N'BillingStaff',
     N'10.0.0.12', N'corr-jkl-004',
     NULL,
     N'{"InvoiceNumber":"INV-2026-000001","TotalAmount":435.00,"Status":"Issued"}',
     N'["InvoiceNumber","TotalAmount","Status","DueDate"]',
     N'Invoice generated for appointment APT-000001', N'2026-07-15 10:10:00', 1),

    -- Clinical note read (PHI access)
    (@ApptSvcId, @ActRead, N'ClinicalNote', N'APT-000001',
     N'user-doctor-001', N'dr.smith', N'Doctor',
     N'172.16.0.5', N'corr-mno-005',
     NULL, NULL, NULL,
     N'Doctor accessed clinical notes for appointment APT-000001', N'2026-07-20 11:00:00', 1);
GO

-- ============================================================
-- SEED: SecurityEvent records
-- ============================================================
DECLARE @AuthSvc UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'AUTH');

INSERT INTO [dbo].[SecurityEvent]
    ([AuditServiceId], [EventType], [UserId], [Username],
     [IpAddress], [UserAgent], [CorrelationId],
     [IsSuccessful], [FailureReason], [RiskScore],
     [Details], [Timestamp])
VALUES
    -- Successful admin login
    (@AuthSvc, N'LoginSuccess', N'user-admin-001', N'admin',
     N'192.168.1.10', N'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
     N'sec-001', 1, NULL, 5,
     N'Admin login from internal network', N'2026-07-26 08:00:00'),

    -- Failed login attempt
    (@AuthSvc, N'LoginFailed', NULL, N'admin',
     N'203.0.113.99', N'curl/7.82.0',
     N'sec-002', 0, N'Invalid password', 60,
     N'Failed login from external IP - possible brute force', N'2026-07-26 07:45:00'),

    -- Failed login attempt (same external IP)
    (@AuthSvc, N'LoginFailed', NULL, N'admin',
     N'203.0.113.99', N'curl/7.82.0',
     N'sec-003', 0, N'Invalid password', 75,
     N'Repeated failed login from external IP', N'2026-07-26 07:46:00'),

    -- Account locked
    (@AuthSvc, N'AccountLocked', N'user-admin-001', N'admin',
     N'203.0.113.99', N'curl/7.82.0',
     N'sec-004', 1, NULL, 90,
     N'Account locked after 5 failed attempts', N'2026-07-26 07:47:00'),

    -- Doctor successful login
    (@AuthSvc, N'LoginSuccess', N'user-doctor-001', N'dr.smith',
     N'172.16.0.5', N'Mozilla/5.0 (Macintosh; Intel Mac OS X)',
     N'sec-005', 1, NULL, 2,
     N'Doctor portal login', N'2026-07-26 08:55:00'),

    -- MFA enabled
    (@AuthSvc, N'MfaEnabled', N'user-patient-001', N'john.doe',
     N'203.0.113.15', N'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0)',
     N'sec-006', 1, NULL, 0,
     N'Patient enabled TOTP MFA via mobile app', N'2026-07-15 18:30:00'),

    -- Password reset
    (@AuthSvc, N'PasswordReset', N'user-patient-002', N'jane.doe',
     N'198.51.100.22', N'Mozilla/5.0 (Windows NT 10.0)',
     N'sec-007', 1, NULL, 5,
     N'Self-service password reset completed', N'2026-07-18 14:20:00');
GO

-- ============================================================
-- SEED: DataAccessLog (HIPAA PHI access records)
-- ============================================================
DECLARE @PatientSvc UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'PATIENT');
DECLARE @ApptSvc    UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'APPOINTMENT');

INSERT INTO [dbo].[DataAccessLog]
    ([AuditServiceId], [UserId], [Username], [UserRole],
     [PatientId], [ResourceType], [ResourceId],
     [AccessPurpose], [IpAddress], [CorrelationId],
     [AccessedAt], [WasEmergencyAccess], [Details])
VALUES
    (@PatientSvc, N'user-doctor-001', N'dr.smith', N'Doctor',
     N'MRN-000001', N'PatientRecord', N'MRN-000001',
     N'Treatment', N'172.16.0.5', N'acc-001',
     N'2026-07-15 08:58:00', 0, N'Doctor reviewed full patient record before consultation'),

    (@PatientSvc, N'user-doctor-001', N'dr.smith', N'Doctor',
     N'MRN-000001', N'MedicalHistory', NULL,
     N'Treatment', N'172.16.0.5', N'acc-002',
     N'2026-07-15 09:01:00', 0, N'Reviewed chronic condition history'),

    (@ApptSvc, N'user-doctor-001', N'dr.smith', N'Doctor',
     N'MRN-000001', N'PatientAllergy', NULL,
     N'Treatment', N'172.16.0.5', N'acc-003',
     N'2026-07-15 09:02:00', 0, N'Checked allergies before prescribing'),

    (@PatientSvc, N'user-billing-001', N'billing1', N'BillingStaff',
     N'MRN-000001', N'PatientInsurance', NULL,
     N'BillingOps', N'10.0.0.12', N'acc-004',
     N'2026-07-15 10:05:00', 0, N'Insurance lookup for invoice generation'),

    (@PatientSvc, N'user-nurse-001', N'nurse.williams', N'Nurse',
     N'MRN-000003', N'VitalSign', NULL,
     N'Treatment', N'172.16.0.8', N'acc-005',
     N'2026-07-26 09:00:00', 0, N'Nurse recorded new vital signs');
GO

-- ============================================================
-- SEED: ApiAccessLog samples
-- ============================================================
DECLARE @GatewaySvc UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'GATEWAY');

INSERT INTO [dbo].[ApiAccessLog]
    ([AuditServiceId], [HttpMethod], [Endpoint], [UserId], [Username],
     [IpAddress], [CorrelationId],
     [RequestedAt], [ResponseAt], [DurationMs], [HttpStatusCode], [IsSuccessful])
VALUES
    (@GatewaySvc, N'POST', N'/api/v1/auth/login',      NULL,              NULL,
     N'203.0.113.15', N'corr-api-001',
     N'2026-07-26 09:00:00', N'2026-07-26 09:00:00.120', 120, 200, 1),

    (@GatewaySvc, N'GET',  N'/api/v1/patients/MRN-000001', N'user-doctor-001', N'dr.smith',
     N'172.16.0.5',  N'corr-api-002',
     N'2026-07-26 09:01:00', N'2026-07-26 09:01:00.085', 85,  200, 1),

    (@GatewaySvc, N'GET',  N'/api/v1/appointments',    N'user-doctor-001', N'dr.smith',
     N'172.16.0.5',  N'corr-api-003',
     N'2026-07-26 09:02:00', N'2026-07-26 09:02:00.210', 210, 200, 1),

    (@GatewaySvc, N'POST', N'/api/v1/appointments',    N'user-recept-001', N'receptionist1',
     N'192.168.1.45', N'corr-api-004',
     N'2026-07-26 10:00:00', N'2026-07-26 10:00:00.345', 345, 201, 1),

    (@GatewaySvc, N'GET',  N'/api/v1/invoices/INV-2026-000002', N'user-billing-001', N'billing1',
     N'10.0.0.12',   N'corr-api-005',
     N'2026-07-26 11:00:00', N'2026-07-26 11:00:00.092', 92,  200, 1),

    (@GatewaySvc, N'DELETE',N'/api/v1/appointments/APT-00099', N'user-recept-001', N'receptionist1',
     N'192.168.1.45', N'corr-api-006',
     N'2026-07-26 11:30:00', N'2026-07-26 11:30:00.055', 55,  404, 0);
GO

-- ============================================================
-- SEED: SystemHealthLog
-- ============================================================
DECLARE @ApptSvcH UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'APPOINTMENT');
DECLARE @NotifSvc UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'NOTIFICATION');
DECLARE @BillSvc  UNIQUEIDENTIFIER = (SELECT [AuditServiceId] FROM [dbo].[AuditService] WHERE [ServiceCode] = N'BILLING');

INSERT INTO [dbo].[SystemHealthLog]
    ([AuditServiceId], [EventType], [Severity], [Message], [Details], [HostName], [Timestamp], [DurationMs])
VALUES
    (@ApptSvcH, N'ServiceStarted',   N'Info',    N'AppointmentService instance started',
     N'{"version":"2.1.0","environment":"production","port":8080}',
     N'app-svc-01', N'2026-07-26 06:00:00', NULL),

    (@ApptSvcH, N'JobStarted',       N'Info',    N'Availability slot generation job initiated',
     N'{"targetDate":"2026-08-26","doctorCount":4}',
     N'app-svc-01', N'2026-07-26 06:05:00', NULL),

    (@ApptSvcH, N'JobCompleted',     N'Info',    N'Availability slot generation job completed',
     N'{"slotsGenerated":320,"targetDate":"2026-08-26","durationMs":4320}',
     N'app-svc-01', N'2026-07-26 06:05:04', 4320),

    (@NotifSvc, N'JobStarted',       N'Info',    N'Appointment reminder dispatch job started',
     N'{"notificationsQueued":28}',
     N'notif-svc-01', N'2026-07-25 09:00:00', NULL),

    (@NotifSvc, N'JobCompleted',     N'Info',    N'Appointment reminder dispatch completed',
     N'{"sent":27,"failed":1,"totalDurationMs":12450}',
     N'notif-svc-01', N'2026-07-25 09:00:12', 12450),

    (@NotifSvc, N'AlertTriggered',   N'Warning', N'1 notification failed to deliver',
     N'{"notificationId":"NTF-000099","channel":"SMS","error":"Invalid phone number"}',
     N'notif-svc-01', N'2026-07-25 09:00:13', NULL),

    (@BillSvc,  N'JobStarted',       N'Info',    N'Overdue invoice scan job started',
     N'{"scanDate":"2026-07-26"}',
     N'bill-svc-01', N'2026-07-26 07:00:00', NULL),

    (@BillSvc,  N'JobCompleted',     N'Info',    N'Overdue invoice scan completed',
     N'{"overdueCount":3,"notificationsQueued":3}',
     N'bill-svc-01', N'2026-07-26 07:00:01', 1240);
GO

PRINT 'AuditDB seed data inserted successfully.';
GO
