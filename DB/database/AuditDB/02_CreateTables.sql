-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Audit Logging
-- Database:     AuditDB
-- Script:       02_CreateTables.sql
-- Description:  Append-only audit tables covering entity
--               change history, security events, API access
--               logs, HIPAA data access tracking, system
--               health events, and data export logs.
--               All tables intentionally omit UpdatedDate /
--               UpdatedBy — audit records are never modified.
-- ============================================================

USE [AuditDB];
GO

-- ============================================================
-- TABLE: AuditService  (Lookup)
-- Why: Identifies which microservice produced each audit
--      record. Enables cross-service correlation and
--      per-service audit reporting.
-- ============================================================
CREATE TABLE [dbo].[AuditService]
(
    [AuditServiceId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AuditService_Id] DEFAULT (NEWSEQUENTIALID()),
    [ServiceCode]     NVARCHAR(30)     NOT NULL,
    [ServiceName]     NVARCHAR(100)    NOT NULL,
    [Description]     NVARCHAR(500)    NULL,
    [IsActive]        BIT              NOT NULL CONSTRAINT [DF_AuditService_IsActive] DEFAULT (1),
    [CreatedDate]     DATETIME2(7)     NOT NULL CONSTRAINT [DF_AuditService_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]       NVARCHAR(256)    NOT NULL,
    [IsDeleted]       BIT              NOT NULL CONSTRAINT [DF_AuditService_IsDeleted] DEFAULT (0),

    CONSTRAINT [PK_AuditService] PRIMARY KEY CLUSTERED ([AuditServiceId] ASC),
    CONSTRAINT [UQ_AuditService_ServiceCode] UNIQUE NONCLUSTERED ([ServiceCode])
);
GO

-- ============================================================
-- TABLE: AuditAction  (Lookup)
-- Why: Standardizes audit action verbs (CREATE, READ, UPDATE,
--      DELETE, LOGIN, LOGOUT, EXPORT, PRINT) across all
--      services for consistent reporting.
-- ============================================================
CREATE TABLE [dbo].[AuditAction]
(
    [AuditActionId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AuditAction_Id] DEFAULT (NEWSEQUENTIALID()),
    [ActionCode]     NVARCHAR(30)     NOT NULL,
    [ActionName]     NVARCHAR(100)    NOT NULL,
    [Category]       NVARCHAR(50)     NOT NULL,   -- 'DataChange', 'Security', 'Access', 'System'
    [Description]    NVARCHAR(500)    NULL,
    [CreatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_AuditAction_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]      NVARCHAR(256)    NOT NULL,
    [IsDeleted]      BIT              NOT NULL CONSTRAINT [DF_AuditAction_IsDeleted] DEFAULT (0),

    CONSTRAINT [PK_AuditAction] PRIMARY KEY CLUSTERED ([AuditActionId] ASC),
    CONSTRAINT [UQ_AuditAction_ActionCode] UNIQUE NONCLUSTERED ([ActionCode]),
    CONSTRAINT [CK_AuditAction_Category] CHECK ([Category] IN (N'DataChange', N'Security', N'Access', N'System'))
);
GO

-- ============================================================
-- TABLE: AuditLog
-- Why: The core append-only HIPAA audit trail capturing every
--      create/update/delete operation across all microservices.
--      Stores both OldValues and NewValues as JSON for
--      complete before/after change diffing.
--      CRITICAL: No UPDATE or DELETE is ever permitted on
--      this table. Enforce via application-layer conventions
--      and optionally a DDL trigger.
-- ============================================================
CREATE TABLE [dbo].[AuditLog]
(
    [AuditLogId]       UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AuditLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]   UNIQUEIDENTIFIER NOT NULL,
    [AuditActionId]    UNIQUEIDENTIFIER NOT NULL,
    [EntityName]       NVARCHAR(100)    NOT NULL,   -- Table/domain object name: 'Patient', 'Appointment'
    [EntityId]         NVARCHAR(100)    NOT NULL,   -- String form of the entity PK
    [UserId]           NVARCHAR(256)    NULL,        -- Auth user who triggered the change
    [Username]         NVARCHAR(256)    NULL,
    [UserRole]         NVARCHAR(100)    NULL,
    [IpAddress]        NVARCHAR(45)     NULL,
    [UserAgent]        NVARCHAR(1024)   NULL,
    [CorrelationId]    NVARCHAR(100)    NULL,        -- Distributed trace ID
    [SessionId]        NVARCHAR(200)    NULL,
    [OldValues]        NVARCHAR(MAX)    NULL,        -- JSON of previous field values
    [NewValues]        NVARCHAR(MAX)    NULL,        -- JSON of new field values
    [ChangedFields]    NVARCHAR(MAX)    NULL,        -- JSON array of changed field names
    [Description]      NVARCHAR(2000)   NULL,
    [Timestamp]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_AuditLog_Timestamp] DEFAULT (SYSUTCDATETIME()),
    [IsSuccessful]     BIT              NOT NULL CONSTRAINT [DF_AuditLog_IsSuccessful] DEFAULT (1),
    [ErrorMessage]     NVARCHAR(2000)   NULL,

    CONSTRAINT [PK_AuditLog] PRIMARY KEY CLUSTERED ([AuditLogId] ASC),
    CONSTRAINT [FK_AuditLog_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId]),
    CONSTRAINT [FK_AuditLog_AuditAction] FOREIGN KEY ([AuditActionId]) REFERENCES [dbo].[AuditAction]([AuditActionId])
);
GO

-- ============================================================
-- TABLE: SecurityEvent
-- Why: Dedicated table for security-sensitive events:
--      login, logout, failed login, password change,
--      role assignment, permission change. Kept separate
--      from AuditLog for targeted SIEM integration and
--      faster security investigation queries.
-- ============================================================
CREATE TABLE [dbo].[SecurityEvent]
(
    [SecurityEventId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_SecurityEvent_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]   UNIQUEIDENTIFIER NOT NULL,
    [EventType]        NVARCHAR(50)     NOT NULL,
    -- 'LoginSuccess','LoginFailed','Logout','PasswordChanged','PasswordReset',
    -- 'MfaEnabled','MfaDisabled','RoleAssigned','RoleRevoked',
    -- 'AccountLocked','AccountUnlocked','SuspiciousActivity'
    [UserId]           NVARCHAR(256)    NULL,
    [Username]         NVARCHAR(256)    NULL,
    [IpAddress]        NVARCHAR(45)     NULL,
    [UserAgent]        NVARCHAR(1024)   NULL,
    [DeviceInfo]       NVARCHAR(512)    NULL,
    [GeoLocation]      NVARCHAR(200)    NULL,
    [CorrelationId]    NVARCHAR(100)    NULL,
    [IsSuccessful]     BIT              NOT NULL CONSTRAINT [DF_SecurityEvent_IsSuccessful] DEFAULT (1),
    [FailureReason]    NVARCHAR(500)    NULL,
    [RiskScore]        TINYINT          NULL,        -- 0-100 anomaly risk score
    [Details]          NVARCHAR(2000)   NULL,
    [Timestamp]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_SecurityEvent_Timestamp] DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT [PK_SecurityEvent] PRIMARY KEY CLUSTERED ([SecurityEventId] ASC),
    CONSTRAINT [FK_SecurityEvent_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId]),
    CONSTRAINT [CK_SecurityEvent_EventType] CHECK ([EventType] IN (
        N'LoginSuccess',N'LoginFailed',N'Logout',N'PasswordChanged',N'PasswordReset',
        N'MfaEnabled',N'MfaDisabled',N'RoleAssigned',N'RoleRevoked',
        N'AccountLocked',N'AccountUnlocked',N'SuspiciousActivity',N'TokenRevoked'
    ))
);
GO

-- ============================================================
-- TABLE: DataAccessLog
-- Why: HIPAA §164.312(b) requires audit controls to record
--      access to PHI. This table tracks every READ of patient
--      records, separate from write-changes in AuditLog.
-- ============================================================
CREATE TABLE [dbo].[DataAccessLog]
(
    [DataAccessLogId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DataAccessLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]   UNIQUEIDENTIFIER NOT NULL,
    [UserId]           NVARCHAR(256)    NOT NULL,
    [Username]         NVARCHAR(256)    NOT NULL,
    [UserRole]         NVARCHAR(100)    NULL,
    [PatientId]        NVARCHAR(100)    NOT NULL,   -- String form, no FK across DBs
    [ResourceType]     NVARCHAR(100)    NOT NULL,   -- 'PatientRecord', 'MedicalHistory', 'Prescription'
    [ResourceId]       NVARCHAR(100)    NULL,
    [AccessPurpose]    NVARCHAR(200)    NULL,        -- 'Treatment', 'BillingOps', 'QualityReview'
    [IpAddress]        NVARCHAR(45)     NULL,
    [CorrelationId]    NVARCHAR(100)    NULL,
    [AccessedAt]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_DataAccessLog_AccessedAt] DEFAULT (SYSUTCDATETIME()),
    [WasEmergencyAccess] BIT            NOT NULL CONSTRAINT [DF_DataAccessLog_Emergency] DEFAULT (0),
    [Details]          NVARCHAR(1000)   NULL,

    CONSTRAINT [PK_DataAccessLog] PRIMARY KEY CLUSTERED ([DataAccessLogId] ASC),
    CONSTRAINT [FK_DataAccessLog_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId])
);
GO

-- ============================================================
-- TABLE: ApiAccessLog
-- Why: Records every inbound API request for rate limiting
--      investigation, performance monitoring, and security
--      analysis. High-volume table — aged out by partition
--      or archival job after 90 days.
-- ============================================================
CREATE TABLE [dbo].[ApiAccessLog]
(
    [ApiAccessLogId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_ApiAccessLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]   UNIQUEIDENTIFIER NOT NULL,
    [HttpMethod]       NVARCHAR(10)     NOT NULL,
    [Endpoint]         NVARCHAR(500)    NOT NULL,
    [QueryString]      NVARCHAR(2000)   NULL,
    [UserId]           NVARCHAR(256)    NULL,
    [Username]         NVARCHAR(256)    NULL,
    [IpAddress]        NVARCHAR(45)     NULL,
    [UserAgent]        NVARCHAR(1024)   NULL,
    [CorrelationId]    NVARCHAR(100)    NULL,
    [RequestedAt]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_ApiAccessLog_RequestedAt] DEFAULT (SYSUTCDATETIME()),
    [ResponseAt]       DATETIME2(7)     NULL,
    [DurationMs]       INT              NULL,
    [HttpStatusCode]   INT              NOT NULL,
    [IsSuccessful]     BIT              NOT NULL CONSTRAINT [DF_ApiAccessLog_IsSuccessful] DEFAULT (1),
    [ErrorMessage]     NVARCHAR(2000)   NULL,

    CONSTRAINT [PK_ApiAccessLog] PRIMARY KEY CLUSTERED ([ApiAccessLogId] ASC),
    CONSTRAINT [FK_ApiAccessLog_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId]),
    CONSTRAINT [CK_ApiAccessLog_HttpMethod] CHECK ([HttpMethod] IN (N'GET',N'POST',N'PUT',N'PATCH',N'DELETE',N'OPTIONS',N'HEAD')),
    CONSTRAINT [CK_ApiAccessLog_HttpStatus] CHECK ([HttpStatusCode] BETWEEN 100 AND 599)
);
GO

-- ============================================================
-- TABLE: DataExportLog
-- Why: HIPAA requires tracking all exports of patient data
--      (reports, CSV downloads, bulk data extracts). This
--      table provides the audit trail for export operations.
-- ============================================================
CREATE TABLE [dbo].[DataExportLog]
(
    [DataExportLogId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DataExportLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]   UNIQUEIDENTIFIER NOT NULL,
    [UserId]           NVARCHAR(256)    NOT NULL,
    [Username]         NVARCHAR(256)    NOT NULL,
    [ExportType]       NVARCHAR(100)    NOT NULL,   -- 'PatientReport', 'BillingExport', 'LabResults'
    [Format]           NVARCHAR(20)     NOT NULL,   -- 'CSV', 'PDF', 'JSON', 'XLSX'
    [RecordCount]      INT              NULL,
    [FileSizeBytes]    BIGINT           NULL,
    [FilterCriteria]   NVARCHAR(2000)   NULL,       -- JSON of applied filters
    [ExportedAt]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_DataExportLog_ExportedAt] DEFAULT (SYSUTCDATETIME()),
    [ExpiresAt]        DATETIME2(7)     NULL,
    [DownloadCount]    INT              NOT NULL CONSTRAINT [DF_DataExportLog_DownloadCount] DEFAULT (0),
    [IpAddress]        NVARCHAR(45)     NULL,
    [CorrelationId]    NVARCHAR(100)    NULL,
    [Notes]            NVARCHAR(1000)   NULL,

    CONSTRAINT [PK_DataExportLog] PRIMARY KEY CLUSTERED ([DataExportLogId] ASC),
    CONSTRAINT [FK_DataExportLog_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId]),
    CONSTRAINT [CK_DataExportLog_Format] CHECK ([Format] IN (N'CSV',N'PDF',N'JSON',N'XLSX',N'XML',N'HL7'))
);
GO

-- ============================================================
-- TABLE: SystemHealthLog
-- Why: Records service health check results, configuration
--      changes, scheduled job outcomes, and infrastructure
--      events. Enables SLA tracking and incident correlation.
-- ============================================================
CREATE TABLE [dbo].[SystemHealthLog]
(
    [SystemHealthLogId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_SystemHealthLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [AuditServiceId]    UNIQUEIDENTIFIER NOT NULL,
    [EventType]         NVARCHAR(50)     NOT NULL,
    -- 'HealthCheck','ConfigChange','JobStarted','JobCompleted',
    -- 'JobFailed','ServiceStarted','ServiceStopped','AlertTriggered'
    [Severity]          NVARCHAR(20)     NOT NULL CONSTRAINT [DF_SystemHealthLog_Severity] DEFAULT (N'Info'),
    -- 'Info', 'Warning', 'Error', 'Critical'
    [Message]           NVARCHAR(2000)   NOT NULL,
    [Details]           NVARCHAR(MAX)    NULL,       -- JSON with structured data
    [HostName]          NVARCHAR(200)    NULL,
    [CorrelationId]     NVARCHAR(100)    NULL,
    [Timestamp]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_SystemHealthLog_Timestamp] DEFAULT (SYSUTCDATETIME()),
    [DurationMs]        INT              NULL,       -- For job/operation duration

    CONSTRAINT [PK_SystemHealthLog] PRIMARY KEY CLUSTERED ([SystemHealthLogId] ASC),
    CONSTRAINT [FK_SystemHealthLog_AuditService] FOREIGN KEY ([AuditServiceId]) REFERENCES [dbo].[AuditService]([AuditServiceId]),
    CONSTRAINT [CK_SystemHealthLog_Severity] CHECK ([Severity] IN (N'Info',N'Warning',N'Error',N'Critical'))
);
GO

PRINT 'AuditDB tables created successfully.';
GO
