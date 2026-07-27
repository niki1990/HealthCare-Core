-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Audit Logging
-- Database:     AuditDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates AuditDB — the centralized, append-only
--               audit store for all microservices. Records
--               every data change, security event, and API
--               access for HIPAA compliance, forensics, and
--               regulatory reporting.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'AuditDB')
BEGIN
    ALTER DATABASE [AuditDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [AuditDB];
END
GO

CREATE DATABASE [AuditDB]
ON PRIMARY
(
    NAME        = N'AuditDB_Data',
    FILENAME    = N'C:\SQLData\AuditDB\AuditDB_Data.mdf',
    SIZE        = 1024MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 256MB
)
LOG ON
(
    NAME        = N'AuditDB_Log',
    FILENAME    = N'C:\SQLData\AuditDB\AuditDB_Log.ldf',
    SIZE        = 256MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 256MB
);
GO

ALTER DATABASE [AuditDB] SET RECOVERY FULL;
ALTER DATABASE [AuditDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [AuditDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [AuditDB] SET AUTO_UPDATE_STATISTICS ON;
-- NOTE: RCSI not set here — AuditDB is append-only (no concurrent updates)
ALTER DATABASE [AuditDB] SET READ_COMMITTED_SNAPSHOT OFF;
ALTER DATABASE [AuditDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'AuditDB created successfully.';
GO
