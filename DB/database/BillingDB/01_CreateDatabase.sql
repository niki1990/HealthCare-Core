-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Billing & Payments
-- Database:     BillingDB
-- Script:       01_CreateDatabase.sql
-- Description:  Creates BillingDB for managing the complete
--               revenue cycle: service charge codes, invoices,
--               line items, payments, refunds, insurance claims,
--               payment plans, and financial reporting data.
-- ============================================================

USE [master];
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'BillingDB')
BEGIN
    ALTER DATABASE [BillingDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [BillingDB];
END
GO

CREATE DATABASE [BillingDB]
ON PRIMARY
(
    NAME        = N'BillingDB_Data',
    FILENAME    = N'C:\SQLData\BillingDB\BillingDB_Data.mdf',
    SIZE        = 512MB,
    MAXSIZE     = UNLIMITED,
    FILEGROWTH  = 128MB
)
LOG ON
(
    NAME        = N'BillingDB_Log',
    FILENAME    = N'C:\SQLData\BillingDB\BillingDB_Log.ldf',
    SIZE        = 128MB,
    MAXSIZE     = 8192MB,
    FILEGROWTH  = 128MB
);
GO

ALTER DATABASE [BillingDB] SET RECOVERY FULL;
ALTER DATABASE [BillingDB] SET AUTO_SHRINK OFF;
ALTER DATABASE [BillingDB] SET AUTO_CREATE_STATISTICS ON;
ALTER DATABASE [BillingDB] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [BillingDB] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [BillingDB] SET ALLOW_SNAPSHOT_ISOLATION ON;
ALTER DATABASE [BillingDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

PRINT 'BillingDB created successfully.';
GO
