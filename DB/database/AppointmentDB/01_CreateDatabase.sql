-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Appointment Scheduling
-- Database:     AppointmentDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates AppointmentDB for managing the full
--               appointment lifecycle: booking, confirmation,
--               check-in, consultation, follow-up, cancellation,
--               waiting lists, and clinical encounter notes.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'AppointmentDB')
BEGIN
    ALTER DATABASE [AppointmentDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [AppointmentDB];
END
GO

CREATE DATABASE [AppointmentDB]
ON PRIMARY
(
    NAME        = N'AppointmentDB_Data',
    FILENAME    = N'C:\SQLData\AppointmentDB\AppointmentDB_Data.mdf',
    SIZE        = 512MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 128MB
)
LOG ON
(
    NAME        = N'AppointmentDB_Log',
    FILENAME    = N'C:\SQLData\AppointmentDB\AppointmentDB_Log.ldf',
    SIZE        = 128MB,
    MAXSIZE     = 8192MB,
    FILEGROWTH  = 128MB
);
GO

ALTER DATABASE [AppointmentDB] SET RECOVERY FULL;
ALTER DATABASE [AppointmentDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [AppointmentDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [AppointmentDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [AppointmentDB] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [AppointmentDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [AppointmentDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'AppointmentDB created successfully.';
GO
