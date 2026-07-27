-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Patient Management
-- Database:     PatientDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates the PatientDB database for storing
--               all patient-related domain data: demographics,
--               medical history, insurance, allergies, vitals,
--               and emergency contacts.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'PatientDB')
BEGIN
    ALTER DATABASE [PatientDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [PatientDB];
END
GO

CREATE DATABASE [PatientDB]
ON PRIMARY
(
    NAME        = N'PatientDB_Data',
    FILENAME    = N'C:\SQLData\PatientDB\PatientDB_Data.mdf',
    SIZE        = 512MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 128MB
)
LOG ON
(
    NAME        = N'PatientDB_Log',
    FILENAME    = N'C:\SQLData\PatientDB\PatientDB_Log.ldf',
    SIZE        = 128MB,
    MAXSIZE     = 4096MB,
    FILEGROWTH  = 128MB
);
GO

ALTER DATABASE [PatientDB] SET RECOVERY FULL;
ALTER DATABASE [PatientDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [PatientDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [PatientDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [PatientDB] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [PatientDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [PatientDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'PatientDB created successfully.';
GO
