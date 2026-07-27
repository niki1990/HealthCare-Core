-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Billing & Payments
-- Database:     BillingDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes for BillingDB covering
--               invoice lookup, payment processing, overdue
--               AR reporting, insurance claim tracking,
--               and revenue reporting queries.
-- ============================================================

USE [BillingDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- Invoice table indexes
-- --------------------------------------------------------

-- Invoice lookup by patient (patient billing history)
CREATE NONCLUSTERED INDEX [IX_Invoice_PatientId_InvoiceDate]
    ON [dbo].[Invoice] ([PatientId], [InvoiceDate] DESC)
    INCLUDE ([InvoiceId], [InvoiceNumber], [TotalAmount], [PaidAmount], [Status])
    WHERE [IsDeleted] = 0;
GO

-- Invoice lookup by appointment (cross-service link)
CREATE NONCLUSTERED INDEX [IX_Invoice_AppointmentId]
    ON [dbo].[Invoice] ([AppointmentId])
    INCLUDE ([InvoiceId], [InvoiceNumber], [Status], [TotalAmount])
    WHERE [IsDeleted] = 0;
GO

-- Invoice lookup by number (billing staff search)
CREATE NONCLUSTERED INDEX [IX_Invoice_InvoiceNumber]
    ON [dbo].[Invoice] ([InvoiceNumber])
    WHERE [IsDeleted] = 0;
GO

-- Overdue AR report (invoices past due date not fully paid)
CREATE NONCLUSTERED INDEX [IX_Invoice_Status_DueDate]
    ON [dbo].[Invoice] ([Status], [DueDate])
    INCLUDE ([InvoiceId], [PatientId], [TotalAmount], [PaidAmount])
    WHERE [Status] IN (N'Issued', N'PartiallyPaid', N'Overdue') AND [IsDeleted] = 0;
GO

-- Doctor revenue report
CREATE NONCLUSTERED INDEX [IX_Invoice_DoctorId_InvoiceDate]
    ON [dbo].[Invoice] ([DoctorId], [InvoiceDate])
    INCLUDE ([TotalAmount], [PaidAmount], [Status])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- InvoiceLineItem table indexes
-- --------------------------------------------------------

-- All line items for an invoice (invoice detail view)
CREATE NONCLUSTERED INDEX [IX_InvoiceLineItem_InvoiceId]
    ON [dbo].[InvoiceLineItem] ([InvoiceId])
    INCLUDE ([ServiceCodeId], [Quantity], [UnitPrice], [LineTotal])
    WHERE [IsDeleted] = 0;
GO

-- Revenue by service code (financial analysis)
CREATE NONCLUSTERED INDEX [IX_InvoiceLineItem_ServiceCodeId]
    ON [dbo].[InvoiceLineItem] ([ServiceCodeId])
    INCLUDE ([InvoiceId], [LineTotal], [CreatedDate])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- Payment table indexes
-- --------------------------------------------------------

-- All payments for an invoice (payment history)
CREATE NONCLUSTERED INDEX [IX_Payment_InvoiceId]
    ON [dbo].[Payment] ([InvoiceId])
    INCLUDE ([PaymentId], [PaymentNumber], [Amount], [Status], [PaymentDate])
    WHERE [IsDeleted] = 0;
GO

-- Payments by patient (patient payment history)
CREATE NONCLUSTERED INDEX [IX_Payment_PatientId_PaymentDate]
    ON [dbo].[Payment] ([PatientId], [PaymentDate] DESC)
    INCLUDE ([InvoiceId], [Amount], [Status], [PaymentMethodId])
    WHERE [IsDeleted] = 0;
GO

-- Pending payments for processing job
CREATE NONCLUSTERED INDEX [IX_Payment_Status_PaymentDate]
    ON [dbo].[Payment] ([Status], [PaymentDate])
    INCLUDE ([PaymentId], [InvoiceId], [Amount])
    WHERE [Status] = N'Pending' AND [IsDeleted] = 0;
GO

-- Transaction reference lookup (gateway reconciliation)
CREATE NONCLUSTERED INDEX [IX_Payment_TransactionReference]
    ON [dbo].[Payment] ([TransactionReference])
    WHERE [TransactionReference] IS NOT NULL AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- Refund table indexes
-- --------------------------------------------------------

-- Refunds per payment
CREATE NONCLUSTERED INDEX [IX_Refund_PaymentId]
    ON [dbo].[Refund] ([PaymentId])
    INCLUDE ([RefundId], [Amount], [Status])
    WHERE [IsDeleted] = 0;
GO

-- Pending refunds for processing
CREATE NONCLUSTERED INDEX [IX_Refund_Status_RefundDate]
    ON [dbo].[Refund] ([Status], [RefundDate])
    WHERE [Status] IN (N'Pending', N'Approved') AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- InsuranceClaim table indexes
-- --------------------------------------------------------

-- Claims by patient
CREATE NONCLUSTERED INDEX [IX_InsuranceClaim_PatientId_ClaimDate]
    ON [dbo].[InsuranceClaim] ([PatientId], [ClaimDate] DESC)
    INCLUDE ([InsuranceClaimId], [ClaimNumber], [Status], [TotalBilledAmount])
    WHERE [IsDeleted] = 0;
GO

-- Claims by appointment (cross-service lookup)
CREATE NONCLUSTERED INDEX [IX_InsuranceClaim_AppointmentId]
    ON [dbo].[InsuranceClaim] ([AppointmentId])
    WHERE [IsDeleted] = 0;
GO

-- Claims by status (claims management worklist)
CREATE NONCLUSTERED INDEX [IX_InsuranceClaim_Status_SubmittedAt]
    ON [dbo].[InsuranceClaim] ([Status], [SubmittedAt])
    INCLUDE ([InsuranceClaimId], [ClaimNumber], [PatientId], [TotalBilledAmount])
    WHERE [IsDeleted] = 0;
GO

-- Denied claims requiring follow-up
CREATE NONCLUSTERED INDEX [IX_InsuranceClaim_Status_Denied]
    ON [dbo].[InsuranceClaim] ([Status])
    INCLUDE ([InsuranceClaimId], [ClaimNumber], [PatientId], [DenialReason])
    WHERE [Status] IN (N'Denied', N'Appealed') AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PaymentPlan table indexes
-- --------------------------------------------------------

-- Active payment plans per patient
CREATE NONCLUSTERED INDEX [IX_PaymentPlan_PatientId_Status]
    ON [dbo].[PaymentPlan] ([PatientId], [Status])
    INCLUDE ([PaymentPlanId], [PlanNumber], [TotalAmount], [PaidAmount], [EndDate])
    WHERE [IsDeleted] = 0;
GO

-- Payment plans with upcoming installments (scheduler job)
CREATE NONCLUSTERED INDEX [IX_PaymentPlan_Status_EndDate]
    ON [dbo].[PaymentPlan] ([Status], [EndDate])
    WHERE [Status] = N'Active' AND [IsDeleted] = 0;
GO

PRINT 'BillingDB indexes created successfully.';
GO
