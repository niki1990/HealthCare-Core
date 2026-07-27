-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Notification Management
-- Database:     NotificationDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates NotificationDB for managing all
--               outbound communications: email, SMS, push
--               notifications, in-app messages, templates,
--               delivery tracking, and preference management.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'NotificationDB')
BEGIN
    ALTER DATABASE [NotificationDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [NotificationDB];
END
GO

CREATE DATABASE [NotificationDB]
ON PRIMARY
(
    NAME        = N'NotificationDB_Data',
    FILENAME    = N'C:\SQLData\NotificationDB\NotificationDB_Data.mdf',
    SIZE        = 256MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 64MB
)
LOG ON
(
    NAME        = N'NotificationDB_Log',
    FILENAME    = N'C:\SQLData\NotificationDB\NotificationDB_Log.ldf',
    SIZE        = 64MB,
    MAXSIZE     = 4096MB,
    FILEGROWTH  = 64MB
);
GO

ALTER DATABASE [NotificationDB] SET RECOVERY FULL;
ALTER DATABASE [NotificationDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [NotificationDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [NotificationDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [NotificationDB] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [NotificationDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [NotificationDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'NotificationDB created successfully.';
GO
