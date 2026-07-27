-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Authentication & Authorization
-- Database:     AuthDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates the AuthDB database with optimal
--               filegroup, recovery model, and settings for
--               a production SQL Server environment.
-- ============================================================

USE [master];
GO

-- --------------------------------------------------------
-- Drop existing database if present (dev/reset scenario)
-- --------------------------------------------------------
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'AuthDB')
BEGIN
    ALTER DATABASE [AuthDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [AuthDB];
END
GO

-- --------------------------------------------------------
-- Create AuthDB
-- --------------------------------------------------------
CREATE DATABASE [AuthDB]
ON PRIMARY
(
    NAME        = N'AuthDB_Data',
    FILENAME    = N'C:\SQLData\AuthDB\AuthDB_Data.mdf',
    SIZE        = 256MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 64MB
)
LOG ON
(
    NAME        = N'AuthDB_Log',
    FILENAME    = N'C:\SQLData\AuthDB\AuthDB_Log.ldf',
    SIZE        = 64MB,
    MAXSIZE     = 2048MB,
    FILEGROWTH  = 64MB
);
GO

ALTER DATABASE [AuthDB] SET RECOVERY FULL;
ALTER DATABASE [AuthDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [AuthDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [AuthDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [AuthDB] SET READ_COMMITTED_SNAPSHOT ON;  -- Enable RCSI for optimistic concurrency
ALTER DATABASE [AuthDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [AuthDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'AuthDB created successfully.';
GO
