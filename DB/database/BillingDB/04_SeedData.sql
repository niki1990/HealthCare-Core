-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Billing & Payments
-- Database:     BillingDB
-- Script:       04_SeedData.sql
-- Description:  Seeds all lookup tables (service codes, tax
--               rates, payment methods) and inserts sample
--               invoices, payments, insurance claims, and a
--               payment plan covering multiple billing states.
-- ============================================================

USE [BillingDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: ServiceCode (CPT codes)
-- ============================================================
INSERT INTO [dbo].[ServiceCode] ([Code], [CodeType], [Description], [Category], [UnitPrice], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    -- Office Visits (CPT E&M codes)
    (N'99201', N'CPT', N'Office visit, new patient, minimal complexity',         N'Office Visit',  75.00,  1, N'system', N'system'),
    (N'99202', N'CPT', N'Office visit, new patient, low complexity',             N'Office Visit',  125.00, 1, N'system', N'system'),
    (N'99203', N'CPT', N'Office visit, new patient, moderate complexity',        N'Office Visit',  175.00, 1, N'system', N'system'),
    (N'99204', N'CPT', N'Office visit, new patient, moderate-high complexity',   N'Office Visit',  250.00, 1, N'system', N'system'),
    (N'99205', N'CPT', N'Office visit, new patient, high complexity',            N'Office Visit',  350.00, 1, N'system', N'system'),
    (N'99211', N'CPT', N'Office visit, established patient, minimal',            N'Office Visit',  50.00,  1, N'system', N'system'),
    (N'99212', N'CPT', N'Office visit, established patient, low complexity',     N'Office Visit',  90.00,  1, N'system', N'system'),
    (N'99213', N'CPT', N'Office visit, established patient, moderate complexity',N'Office Visit',  150.00, 1, N'system', N'system'),
    (N'99214', N'CPT', N'Office visit, established patient, moderate-high',      N'Office Visit',  200.00, 1, N'system', N'system'),
    (N'99215', N'CPT', N'Office visit, established patient, high complexity',    N'Office Visit',  275.00, 1, N'system', N'system'),
    -- Annual Wellness
    (N'99395', N'CPT', N'Periodic preventive medicine, 18-39 years',             N'Wellness',      350.00, 1, N'system', N'system'),
    (N'99396', N'CPT', N'Periodic preventive medicine, 40-64 years',             N'Wellness',      400.00, 1, N'system', N'system'),
    -- Lab / Diagnostics
    (N'80053', N'CPT', N'Comprehensive metabolic panel',                          N'Laboratory',    85.00,  1, N'system', N'system'),
    (N'85025', N'CPT', N'Complete blood count (CBC)',                              N'Laboratory',    45.00,  1, N'system', N'system'),
    (N'80061', N'CPT', N'Lipid panel',                                             N'Laboratory',    65.00,  1, N'system', N'system'),
    (N'93000', N'CPT', N'Electrocardiogram (ECG/EKG)',                             N'Cardiology',    120.00, 1, N'system', N'system'),
    (N'93306', N'CPT', N'Echocardiogram with Doppler',                             N'Cardiology',    750.00, 1, N'system', N'system'),
    (N'71046', N'CPT', N'Chest X-ray, 2 views',                                    N'Radiology',     200.00, 1, N'system', N'system'),
    -- Telemedicine
    (N'99441', N'CPT', N'Telephone evaluation, 5-10 minutes',                     N'Telemedicine',  75.00,  1, N'system', N'system'),
    (N'99443', N'CPT', N'Telephone evaluation, 21-30 minutes',                    N'Telemedicine',  150.00, 1, N'system', N'system'),
    -- Custom fees
    (N'ADMIN-FEE', N'Custom', N'Administrative processing fee',                    N'Administrative', 25.00, 1, N'system', N'system'),
    (N'LATE-CANCEL', N'Custom', N'Late cancellation fee (< 24 hours)',             N'Administrative', 50.00, 1, N'system', N'system');
GO

-- ============================================================
-- SEED: TaxRate
-- ============================================================
INSERT INTO [dbo].[TaxRate] ([TaxCode], [TaxName], [Rate], [Jurisdiction], [IsActive], [EffectiveFrom], [CreatedBy], [UpdatedBy])
VALUES
    (N'TAX_EXEMPT', N'Tax Exempt',           0.0000, N'Federal',      1, N'2020-01-01', N'system', N'system'),
    (N'NY_SALES',   N'New York Sales Tax',   0.0875, N'New York',     1, N'2020-01-01', N'system', N'system'),
    (N'CA_SALES',   N'California Sales Tax', 0.0725, N'California',   1, N'2020-01-01', N'system', N'system'),
    (N'TX_SALES',   N'Texas Sales Tax',      0.0625, N'Texas',        1, N'2020-01-01', N'system', N'system'),
    (N'FL_SALES',   N'Florida Sales Tax',    0.0600, N'Florida',      1, N'2020-01-01', N'system', N'system');
GO

-- ============================================================
-- SEED: PaymentMethod
-- ============================================================
INSERT INTO [dbo].[PaymentMethod] ([MethodCode], [MethodName], [IsElectronic], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (N'CASH',       N'Cash',                          0, 1, N'system', N'system'),
    (N'CREDIT',     N'Credit Card',                   1, 1, N'system', N'system'),
    (N'DEBIT',      N'Debit Card',                    1, 1, N'system', N'system'),
    (N'CHECK',      N'Check',                         0, 1, N'system', N'system'),
    (N'INSURANCE',  N'Insurance Direct',              1, 1, N'system', N'system'),
    (N'ACH',        N'ACH Bank Transfer',             1, 1, N'system', N'system'),
    (N'PAYPAL',     N'PayPal',                        1, 1, N'system', N'system'),
    (N'STRIPE',     N'Stripe',                        1, 1, N'system', N'system'),
    (N'FSA',        N'FSA / HSA Card',                1, 1, N'system', N'system'),
    (N'WAIVED',     N'Waived / Write-Off',            0, 1, N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Invoices and Payments
-- ============================================================
DECLARE @SvcCode99204  UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'99204');
DECLARE @SvcCode93000  UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'93000');
DECLARE @SvcCode80061  UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'80061');
DECLARE @SvcCode99213  UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'99213');
DECLARE @TaxExempt     UNIQUEIDENTIFIER = (SELECT [TaxRateId] FROM [dbo].[TaxRate] WHERE [TaxCode] = N'TAX_EXEMPT');
DECLARE @PayCreditCard UNIQUEIDENTIFIER = (SELECT [PaymentMethodId] FROM [dbo].[PaymentMethod] WHERE [MethodCode] = N'CREDIT');
DECLARE @PayInsurance  UNIQUEIDENTIFIER = (SELECT [PaymentMethodId] FROM [dbo].[PaymentMethod] WHERE [MethodCode] = N'INSURANCE');

-- Cross-service IDs (illustrative - matches AppointmentDB seed appointments)
DECLARE @PatientA    UNIQUEIDENTIFIER = NEWID();
DECLARE @PatientB    UNIQUEIDENTIFIER = NEWID();
DECLARE @DoctorA     UNIQUEIDENTIFIER = NEWID();
DECLARE @AppointmentA UNIQUEIDENTIFIER = NEWID();
DECLARE @AppointmentB UNIQUEIDENTIFIER = NEWID();

-- ---- Invoice 1: Completed, fully paid ----
DECLARE @Inv1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Claim1Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[InsuranceClaim]
    ([InsuranceClaimId], [ClaimNumber], [PatientId], [InsuranceProviderCode], [PolicyNumber],
     [AppointmentId], [ClaimDate], [TotalBilledAmount], [AllowedAmount],
     [CopayAmount], [DeductibleAmount], [CoInsuranceAmount],
     [InsurancePaidAmount], [PatientResponsibility],
     [Status], [SubmittedAt], [AdjudicatedAt], [AuthorizationNumber],
     [CreatedBy], [UpdatedBy])
VALUES
    (@Claim1Id, N'CLM-2026-000001', @PatientA, N'BCBS', N'BCB-9912345',
     @AppointmentA, N'2026-07-15', 435.00, 380.00,
     25.00, 0.00, 76.00,
     304.00, 131.00,
     N'Paid', N'2026-07-16 08:00:00', N'2026-07-25 10:00:00', N'AUTH-88221',
     N'system', N'system');

INSERT INTO [dbo].[Invoice]
    ([InvoiceId], [InvoiceNumber], [PatientId], [DoctorId], [AppointmentId], [InsuranceClaimId],
     [InvoiceDate], [DueDate],
     [SubTotal], [DiscountAmount], [TaxAmount], [TotalAmount],
     [InsuranceCoveredAmount], [PatientDueAmount], [PaidAmount],
     [Status], [CurrencyCode], [CreatedBy], [UpdatedBy])
VALUES
    (@Inv1Id, N'INV-2026-000001', @PatientA, @DoctorA, @AppointmentA, @Claim1Id,
     N'2026-07-15', N'2026-08-14',
     435.00, 0.00, 0.00, 435.00,
     304.00, 131.00, 131.00,
     N'Paid', N'USD', N'system', N'system');

-- Update claim with InvoiceId
UPDATE [dbo].[InsuranceClaim] SET [InvoiceId] = @Inv1Id WHERE [InsuranceClaimId] = @Claim1Id;
GO

-- Invoice line items for Invoice 1
DECLARE @Inv1 UNIQUEIDENTIFIER = (SELECT [InvoiceId] FROM [dbo].[Invoice] WHERE [InvoiceNumber] = N'INV-2026-000001');
DECLARE @SC99204 UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'99204');
DECLARE @SC93000 UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'93000');
DECLARE @SC80061 UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'80061');
DECLARE @TaxEx   UNIQUEIDENTIFIER = (SELECT [TaxRateId] FROM [dbo].[TaxRate] WHERE [TaxCode] = N'TAX_EXEMPT');

INSERT INTO [dbo].[InvoiceLineItem]
    ([InvoiceId], [ServiceCodeId], [Description], [Quantity], [UnitPrice],
     [DiscountPercent], [DiscountAmount], [TaxRateId], [TaxAmount], [LineTotal],
     [CreatedBy], [UpdatedBy])
VALUES
    (@Inv1, @SC99204, N'New patient office visit, moderate-high complexity', 1, 250.00, 0, 0, @TaxEx, 0, 250.00, N'system', N'system'),
    (@Inv1, @SC93000, N'12-lead ECG with interpretation',                    1, 120.00, 0, 0, @TaxEx, 0, 120.00, N'system', N'system'),
    (@Inv1, @SC80061, N'Lipid panel - fasting',                              1,  65.00, 0, 0, @TaxEx, 0,  65.00, N'system', N'system');
GO

-- Payment records for Invoice 1
DECLARE @Inv1P UNIQUEIDENTIFIER = (SELECT [InvoiceId] FROM [dbo].[Invoice] WHERE [InvoiceNumber] = N'INV-2026-000001');
DECLARE @PayIns UNIQUEIDENTIFIER = (SELECT [PaymentMethodId] FROM [dbo].[PaymentMethod] WHERE [MethodCode] = N'INSURANCE');
DECLARE @PayCC  UNIQUEIDENTIFIER = (SELECT [PaymentMethodId] FROM [dbo].[PaymentMethod] WHERE [MethodCode] = N'CREDIT');

INSERT INTO [dbo].[Payment]
    ([PaymentNumber], [InvoiceId], [PatientId], [PaymentMethodId], [PaymentDate],
     [Amount], [CurrencyCode], [PayerType], [Status], [ProcessedAt],
     [TransactionReference], [CreatedBy], [UpdatedBy])
VALUES
    (N'PAY-2026-000001', @Inv1P, NEWID(), @PayIns, N'2026-07-25 10:05:00',
     304.00, N'USD', N'Insurance', N'Completed', N'2026-07-25 10:05:00',
     N'TXN-INS-8821199', N'system', N'system'),
    (N'PAY-2026-000002', @Inv1P, NEWID(), @PayCC,  N'2026-07-26 11:00:00',
     131.00, N'USD', N'Patient', N'Completed', N'2026-07-26 11:00:00',
     N'TXN-CC-4455678', N'system', N'system');
GO

-- ---- Invoice 2: Issued, partially paid (patient has outstanding balance) ----
DECLARE @Inv2Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[Invoice]
    ([InvoiceId], [InvoiceNumber], [PatientId], [DoctorId], [AppointmentId],
     [InvoiceDate], [DueDate],
     [SubTotal], [DiscountAmount], [TaxAmount], [TotalAmount],
     [InsuranceCoveredAmount], [PatientDueAmount], [PaidAmount],
     [Status], [CurrencyCode], [CreatedBy], [UpdatedBy])
VALUES
    (@Inv2Id, N'INV-2026-000002', NEWID(), NEWID(), NEWID(),
     N'2026-07-20', N'2026-08-19',
     150.00, 0.00, 0.00, 150.00,
     120.00, 30.00, 0.00,
     N'Issued', N'USD', N'system', N'system');

DECLARE @SC99213P UNIQUEIDENTIFIER = (SELECT [ServiceCodeId] FROM [dbo].[ServiceCode] WHERE [Code] = N'99213');
DECLARE @TaxExP   UNIQUEIDENTIFIER = (SELECT [TaxRateId] FROM [dbo].[TaxRate] WHERE [TaxCode] = N'TAX_EXEMPT');

INSERT INTO [dbo].[InvoiceLineItem]
    ([InvoiceId], [ServiceCodeId], [Description], [Quantity], [UnitPrice],
     [DiscountPercent], [DiscountAmount], [TaxRateId], [TaxAmount], [LineTotal],
     [CreatedBy], [UpdatedBy])
VALUES
    (@Inv2Id, @SC99213P, N'Established patient visit, moderate complexity', 1, 150.00, 0, 0, @TaxExP, 0, 150.00, N'system', N'system');
GO

PRINT 'BillingDB seed data inserted successfully.';
GO
