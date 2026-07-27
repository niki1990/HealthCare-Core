-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Doctor / Provider Management
-- Database:     DoctorDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates the DoctorDB database for all
--               physician and provider domain data: profiles,
--               specialties, qualifications, schedules,
--               availability slots, and leave management.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'DoctorDB')
BEGIN
    ALTER DATABASE [DoctorDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [DoctorDB];
END
GO

CREATE DATABASE [DoctorDB]
ON PRIMARY
(
    NAME        = N'DoctorDB_Data',
    FILENAME    = N'C:\SQLData\DoctorDB\DoctorDB_Data.mdf',
    SIZE        = 256MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 64MB
)
LOG ON
(
    NAME        = N'DoctorDB_Log',
    FILENAME    = N'C:\SQLData\DoctorDB\DoctorDB_Log.ldf',
    SIZE        = 64MB,
    MAXSIZE     = 2048MB,
    FILEGROWTH  = 64MB
);
GO

ALTER DATABASE [DoctorDB] SET RECOVERY FULL;
ALTER DATABASE [DoctorDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [DoctorDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [DoctorDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [DoctorDB] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [DoctorDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [DoctorDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'DoctorDB created successfully.';
GO
