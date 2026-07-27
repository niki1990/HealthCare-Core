-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Audit Logging
-- Database:     AuditDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes for AuditDB. All indexes
--               are designed for high-volume INSERT workloads
--               and retrospective query patterns (compliance
--               investigations, security forensics, reporting).
--               Clustered PKs use NEWSEQUENTIALID() for
--               minimal page fragmentation on append writes.
-- ============================================================

USE [AuditDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- AuditLog table indexes
-- --------------------------------------------------------

-- Entity-specific audit trail (most frequent compliance query)
CREATE NONCLUSTERED INDEX [IX_AuditLog_EntityName_EntityId_Timestamp]
    ON [dbo].[AuditLog] ([EntityName], [EntityId], [Timestamp] DESC)
    INCLUDE ([AuditLogId], [AuditServiceId], [AuditActionId], [UserId], [Username]);
GO

-- User-specific change history (who did what)
CREATE NONCLUSTERED INDEX [IX_AuditLog_UserId_Timestamp]
    ON [dbo].[AuditLog] ([UserId], [Timestamp] DESC)
    INCLUDE ([AuditLogId], [EntityName], [EntityId], [AuditActionId])
    WHERE [UserId] IS NOT NULL;
GO

-- Service + time range query (per-microservice audit report)
CREATE NONCLUSTERED INDEX [IX_AuditLog_AuditServiceId_Timestamp]
    ON [dbo].[AuditLog] ([AuditServiceId], [Timestamp] DESC)
    INCLUDE ([AuditLogId], [EntityName], [AuditActionId], [IsSuccessful]);
GO

-- Action-type filter (e.g., all DELETEs in the last 30 days)
CREATE NONCLUSTERED INDEX [IX_AuditLog_AuditActionId_Timestamp]
    ON [dbo].[AuditLog] ([AuditActionId], [Timestamp] DESC)
    INCLUDE ([AuditLogId], [EntityName], [EntityId], [UserId]);
GO

-- Distributed trace correlation
CREATE NONCLUSTERED INDEX [IX_AuditLog_CorrelationId]
    ON [dbo].[AuditLog] ([CorrelationId])
    WHERE [CorrelationId] IS NOT NULL;
GO

-- Failed operations investigation
CREATE NONCLUSTERED INDEX [IX_AuditLog_IsSuccessful_Timestamp]
    ON [dbo].[AuditLog] ([IsSuccessful], [Timestamp] DESC)
    WHERE [IsSuccessful] = 0;
GO

-- --------------------------------------------------------
-- SecurityEvent table indexes
-- --------------------------------------------------------

-- Security dashboard: recent events by type
CREATE NONCLUSTERED INDEX [IX_SecurityEvent_EventType_Timestamp]
    ON [dbo].[SecurityEvent] ([EventType], [Timestamp] DESC)
    INCLUDE ([SecurityEventId], [UserId], [Username], [IpAddress], [IsSuccessful]);
GO

-- Failed login brute-force detection: IP + time window
CREATE NONCLUSTERED INDEX [IX_SecurityEvent_IpAddress_Timestamp]
    ON [dbo].[SecurityEvent] ([IpAddress], [Timestamp] DESC)
    INCLUDE ([EventType], [UserId], [IsSuccessful])
    WHERE [IpAddress] IS NOT NULL;
GO

-- User account security history
CREATE NONCLUSTERED INDEX [IX_SecurityEvent_UserId_Timestamp]
    ON [dbo].[SecurityEvent] ([UserId], [Timestamp] DESC)
    WHERE [UserId] IS NOT NULL;
GO

-- High-risk event alerting
CREATE NONCLUSTERED INDEX [IX_SecurityEvent_RiskScore_Timestamp]
    ON [dbo].[SecurityEvent] ([RiskScore] DESC, [Timestamp] DESC)
    WHERE [RiskScore] IS NOT NULL;
GO

-- --------------------------------------------------------
-- DataAccessLog table indexes
-- --------------------------------------------------------

-- HIPAA patient access audit: who accessed patient X
CREATE NONCLUSTERED INDEX [IX_DataAccessLog_PatientId_AccessedAt]
    ON [dbo].[DataAccessLog] ([PatientId], [AccessedAt] DESC)
    INCLUDE ([UserId], [Username], [ResourceType], [AccessPurpose]);
GO

-- User access pattern: what patient data did user X access
CREATE NONCLUSTERED INDEX [IX_DataAccessLog_UserId_AccessedAt]
    ON [dbo].[DataAccessLog] ([UserId], [AccessedAt] DESC)
    INCLUDE ([PatientId], [ResourceType]);
GO

-- Emergency access override tracking
CREATE NONCLUSTERED INDEX [IX_DataAccessLog_WasEmergencyAccess]
    ON [dbo].[DataAccessLog] ([WasEmergencyAccess], [AccessedAt] DESC)
    WHERE [WasEmergencyAccess] = 1;
GO

-- --------------------------------------------------------
-- ApiAccessLog table indexes
-- --------------------------------------------------------

-- Endpoint performance monitoring
CREATE NONCLUSTERED INDEX [IX_ApiAccessLog_Endpoint_RequestedAt]
    ON [dbo].[ApiAccessLog] ([Endpoint], [RequestedAt] DESC)
    INCLUDE ([HttpStatusCode], [DurationMs], [UserId]);
GO

-- Error rate analysis
CREATE NONCLUSTERED INDEX [IX_ApiAccessLog_HttpStatusCode_RequestedAt]
    ON [dbo].[ApiAccessLog] ([HttpStatusCode], [RequestedAt] DESC)
    WHERE [HttpStatusCode] >= 400;
GO

-- Per-user API usage
CREATE NONCLUSTERED INDEX [IX_ApiAccessLog_UserId_RequestedAt]
    ON [dbo].[ApiAccessLog] ([UserId], [RequestedAt] DESC)
    WHERE [UserId] IS NOT NULL;
GO

-- Rate limiting: IP-based request volume
CREATE NONCLUSTERED INDEX [IX_ApiAccessLog_IpAddress_RequestedAt]
    ON [dbo].[ApiAccessLog] ([IpAddress], [RequestedAt] DESC)
    WHERE [IpAddress] IS NOT NULL;
GO

-- Slow API investigation (DurationMs threshold)
CREATE NONCLUSTERED INDEX [IX_ApiAccessLog_DurationMs_RequestedAt]
    ON [dbo].[ApiAccessLog] ([DurationMs] DESC, [RequestedAt] DESC)
    WHERE [DurationMs] IS NOT NULL;
GO

-- --------------------------------------------------------
-- DataExportLog table indexes
-- --------------------------------------------------------

-- Export history per user
CREATE NONCLUSTERED INDEX [IX_DataExportLog_UserId_ExportedAt]
    ON [dbo].[DataExportLog] ([UserId], [ExportedAt] DESC);
GO

-- Export type reporting
CREATE NONCLUSTERED INDEX [IX_DataExportLog_ExportType_ExportedAt]
    ON [dbo].[DataExportLog] ([ExportType], [ExportedAt] DESC);
GO

-- --------------------------------------------------------
-- SystemHealthLog table indexes
-- --------------------------------------------------------

-- Service health dashboard
CREATE NONCLUSTERED INDEX [IX_SystemHealthLog_AuditServiceId_Timestamp]
    ON [dbo].[SystemHealthLog] ([AuditServiceId], [Timestamp] DESC)
    INCLUDE ([EventType], [Severity], [Message]);
GO

-- Critical/error event alerting
CREATE NONCLUSTERED INDEX [IX_SystemHealthLog_Severity_Timestamp]
    ON [dbo].[SystemHealthLog] ([Severity], [Timestamp] DESC)
    WHERE [Severity] IN (N'Error', N'Critical');
GO

PRINT 'AuditDB indexes created successfully.';
GO
