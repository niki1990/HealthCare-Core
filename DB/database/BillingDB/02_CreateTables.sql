-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Billing & Payments
-- Database:     BillingDB
-- Script:       02_CreateTables.sql
-- Description:  All billing domain tables normalized to 3NF.
--               Covers CPT/service codes, tax rates, invoice
--               lifecycle, line items, payments, refunds,
--               insurance claims, and payment plans.
-- ============================================================

USE [BillingDB];
GO

-- ============================================================
-- TABLE: ServiceCode  (Lookup)
-- Why: Maps CPT (Current Procedural Terminology) and custom
--      service codes to descriptions and standard fees.
--      Ensures consistent pricing across all invoices and
--      enables insurance claim submission with proper codes.
-- ============================================================
CREATE TABLE [dbo].[ServiceCode]
(
    [ServiceCodeId]    UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_ServiceCode_Id] DEFAULT (NEWSEQUENTIALID()),
    [Code]             NVARCHAR(20)     NOT NULL,   -- CPT code e.g., '99213'
    [CodeType]         NVARCHAR(20)     NOT NULL,   -- 'CPT', 'HCPCS', 'ICD10', 'Custom'
    [Description]      NVARCHAR(500)    NOT NULL,
    [Category]         NVARCHAR(100)    NULL,       -- 'Office Visit', 'Procedure', 'Lab'
    [UnitPrice]        DECIMAL(18,2)    NOT NULL,
    [IsActive]         BIT              NOT NULL CONSTRAINT [DF_ServiceCode_IsActive] DEFAULT (1),
    [CreatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_ServiceCode_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]        NVARCHAR(256)    NOT NULL,
    [UpdatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_ServiceCode_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]        NVARCHAR(256)    NOT NULL,
    [IsDeleted]        BIT              NOT NULL CONSTRAINT [DF_ServiceCode_IsDeleted] DEFAULT (0),
    [RowVersion]       ROWVERSION       NOT NULL,

    CONSTRAINT [PK_ServiceCode] PRIMARY KEY CLUSTERED ([ServiceCodeId] ASC),
    CONSTRAINT [UQ_ServiceCode_Code] UNIQUE NONCLUSTERED ([Code]),
    CONSTRAINT [CK_ServiceCode_UnitPrice] CHECK ([UnitPrice] >= 0),
    CONSTRAINT [CK_ServiceCode_CodeType] CHECK ([CodeType] IN (N'CPT', N'HCPCS', N'ICD10', N'Custom'))
);
GO

-- ============================================================
-- TABLE: TaxRate  (Lookup)
-- Why: Stores jurisdiction-specific tax rates. Healthcare
--      services may be tax-exempt or subject to state taxes.
--      Normalizing rates avoids hardcoding in invoices.
-- ============================================================
CREATE TABLE [dbo].[TaxRate]
(
    [TaxRateId]     UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_TaxRate_Id] DEFAULT (NEWSEQUENTIALID()),
    [TaxCode]       NVARCHAR(20)     NOT NULL,
    [TaxName]       NVARCHAR(100)    NOT NULL,
    [Rate]          DECIMAL(5,4)     NOT NULL,   -- e.g., 0.0875 = 8.75%
    [Jurisdiction]  NVARCHAR(100)    NULL,       -- State / country
    [IsActive]      BIT              NOT NULL CONSTRAINT [DF_TaxRate_IsActive] DEFAULT (1),
    [EffectiveFrom] DATE             NOT NULL,
    [EffectiveTo]   DATE             NULL,
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_TaxRate_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_TaxRate_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_TaxRate_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_TaxRate] PRIMARY KEY CLUSTERED ([TaxRateId] ASC),
    CONSTRAINT [UQ_TaxRate_TaxCode] UNIQUE NONCLUSTERED ([TaxCode]),
    CONSTRAINT [CK_TaxRate_Rate] CHECK ([Rate] >= 0 AND [Rate] <= 1),
    CONSTRAINT [CK_TaxRate_Dates] CHECK ([EffectiveTo] IS NULL OR [EffectiveTo] >= [EffectiveFrom])
);
GO

-- ============================================================
-- TABLE: PaymentMethod  (Lookup)
-- Why: Standardizes accepted payment methods (Cash, Card,
--      Insurance, etc.) enabling payment processing routing
--      and financial reconciliation by tender type.
-- ============================================================
CREATE TABLE [dbo].[PaymentMethod]
(
    [PaymentMethodId]   UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PaymentMethod_Id] DEFAULT (NEWSEQUENTIALID()),
    [MethodCode]        NVARCHAR(30)     NOT NULL,
    [MethodName]        NVARCHAR(100)    NOT NULL,
    [IsElectronic]      BIT              NOT NULL CONSTRAINT [DF_PaymentMethod_IsElectronic] DEFAULT (1),
    [IsActive]          BIT              NOT NULL CONSTRAINT [DF_PaymentMethod_IsActive] DEFAULT (1),
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PaymentMethod_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_PaymentMethod_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_PaymentMethod_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PaymentMethod] PRIMARY KEY CLUSTERED ([PaymentMethodId] ASC),
    CONSTRAINT [UQ_PaymentMethod_MethodCode] UNIQUE NONCLUSTERED ([MethodCode])
);
GO

-- ============================================================
-- TABLE: InsuranceClaim  (pre-declared before Invoice so FK
--        can be set up bidirectionally)
-- Why: Tracks the submission and adjudication of insurance
--      claims per invoice. Separated from Invoice to handle
--      multi-payer scenarios and re-submission workflows.
-- ============================================================
CREATE TABLE [dbo].[InsuranceClaim]
(
    [InsuranceClaimId]      UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_InsuranceClaim_Id] DEFAULT (NEWSEQUENTIALID()),
    [ClaimNumber]           NVARCHAR(50)     NOT NULL,
    [PatientId]             UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [PatientInsuranceId]    UNIQUEIDENTIFIER NULL,       -- Ref: PatientDB.PatientInsurance
    [InsuranceProviderCode] NVARCHAR(50)     NOT NULL,   -- Denormalized from PatientDB for isolation
    [PolicyNumber]          NVARCHAR(100)    NOT NULL,
    [AppointmentId]         UNIQUEIDENTIFIER NOT NULL,   -- Ref: AppointmentDB.Appointment
    [ClaimDate]             DATE             NOT NULL CONSTRAINT [DF_InsuranceClaim_ClaimDate] DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    [TotalBilledAmount]     DECIMAL(18,2)    NOT NULL,
    [AllowedAmount]         DECIMAL(18,2)    NULL,
    [CopayAmount]           DECIMAL(18,2)    NULL CONSTRAINT [DF_InsuranceClaim_CopayAmount] DEFAULT (0),
    [DeductibleAmount]      DECIMAL(18,2)    NULL CONSTRAINT [DF_InsuranceClaim_DeductibleAmount] DEFAULT (0),
    [CoInsuranceAmount]     DECIMAL(18,2)    NULL CONSTRAINT [DF_InsuranceClaim_CoInsuranceAmount] DEFAULT (0),
    [InsurancePaidAmount]   DECIMAL(18,2)    NULL CONSTRAINT [DF_InsuranceClaim_PaidAmount] DEFAULT (0),
    [PatientResponsibility] DECIMAL(18,2)    NULL CONSTRAINT [DF_InsuranceClaim_PatientResponsibility] DEFAULT (0),
    [Status]                NVARCHAR(30)     NOT NULL CONSTRAINT [DF_InsuranceClaim_Status] DEFAULT (N'Draft'),
    -- Status: Draft, Submitted, Acknowledged, Pending, Approved, PartiallyApproved, Denied, Appealed, Paid, Void
    [SubmittedAt]           DATETIME2(7)     NULL,
    [AdjudicatedAt]         DATETIME2(7)     NULL,
    [DenialReason]          NVARCHAR(1000)   NULL,
    [AuthorizationNumber]   NVARCHAR(100)    NULL,
    [Notes]                 NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsuranceClaim_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsuranceClaim_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_InsuranceClaim_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_InsuranceClaim] PRIMARY KEY CLUSTERED ([InsuranceClaimId] ASC),
    CONSTRAINT [UQ_InsuranceClaim_ClaimNumber] UNIQUE NONCLUSTERED ([ClaimNumber]),
    CONSTRAINT [CK_InsuranceClaim_Status] CHECK ([Status] IN (N'Draft',N'Submitted',N'Acknowledged',N'Pending',N'Approved',N'PartiallyApproved',N'Denied',N'Appealed',N'Paid',N'Void')),
    CONSTRAINT [CK_InsuranceClaim_TotalBilled] CHECK ([TotalBilledAmount] >= 0),
    CONSTRAINT [CK_InsuranceClaim_AllowedAmount] CHECK ([AllowedAmount] IS NULL OR [AllowedAmount] >= 0)
);
GO

-- ============================================================
-- TABLE: Invoice
-- Why: The core financial record for every billable encounter.
--      One invoice per appointment (or patient visit episode).
--      Links to InsuranceClaim for payer adjudication and
--      tracks full payment lifecycle from Issued to Paid.
-- ============================================================
CREATE TABLE [dbo].[Invoice]
(
    [InvoiceId]           UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Invoice_InvoiceId] DEFAULT (NEWSEQUENTIALID()),
    [InvoiceNumber]       NVARCHAR(30)     NOT NULL,    -- Human-readable: INV-2026-000001
    [PatientId]           UNIQUEIDENTIFIER NOT NULL,    -- Ref: PatientDB.Patient
    [DoctorId]            UNIQUEIDENTIFIER NOT NULL,    -- Ref: DoctorDB.Doctor
    [AppointmentId]       UNIQUEIDENTIFIER NOT NULL,    -- Ref: AppointmentDB.Appointment
    [InsuranceClaimId]    UNIQUEIDENTIFIER NULL,        -- Set after claim is created
    [InvoiceDate]         DATE             NOT NULL CONSTRAINT [DF_Invoice_InvoiceDate] DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    [DueDate]             DATE             NOT NULL,
    [SubTotal]            DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_SubTotal] DEFAULT (0),
    [DiscountAmount]      DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_DiscountAmount] DEFAULT (0),
    [TaxAmount]           DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_TaxAmount] DEFAULT (0),
    [TotalAmount]         DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_TotalAmount] DEFAULT (0),
    [InsuranceCoveredAmount] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Invoice_InsuranceCovered] DEFAULT (0),
    [PatientDueAmount]    DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_PatientDue] DEFAULT (0),
    [PaidAmount]          DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_Invoice_PaidAmount] DEFAULT (0),
    [OutstandingAmount]   AS ([PatientDueAmount] - [PaidAmount]) PERSISTED,  -- Computed column
    [Status]              NVARCHAR(20)     NOT NULL CONSTRAINT [DF_Invoice_Status] DEFAULT (N'Draft'),
    -- Status: Draft, Issued, PartiallyPaid, Paid, Overdue, Void, Refunded
    [CurrencyCode]        NVARCHAR(3)      NOT NULL CONSTRAINT [DF_Invoice_CurrencyCode] DEFAULT (N'USD'),
    [Notes]               NVARCHAR(2000)   NULL,
    [VoidedAt]            DATETIME2(7)     NULL,
    [VoidedBy]            NVARCHAR(256)    NULL,
    [VoidReason]          NVARCHAR(500)    NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Invoice_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Invoice_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_Invoice_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Invoice] PRIMARY KEY CLUSTERED ([InvoiceId] ASC),
    CONSTRAINT [FK_Invoice_InsuranceClaim] FOREIGN KEY ([InsuranceClaimId]) REFERENCES [dbo].[InsuranceClaim]([InsuranceClaimId]),
    CONSTRAINT [UQ_Invoice_InvoiceNumber] UNIQUE NONCLUSTERED ([InvoiceNumber]),
    CONSTRAINT [UQ_Invoice_AppointmentId] UNIQUE NONCLUSTERED ([AppointmentId]),  -- One invoice per appointment
    CONSTRAINT [CK_Invoice_Status] CHECK ([Status] IN (N'Draft',N'Issued',N'PartiallyPaid',N'Paid',N'Overdue',N'Void',N'Refunded')),
    CONSTRAINT [CK_Invoice_SubTotal] CHECK ([SubTotal] >= 0),
    CONSTRAINT [CK_Invoice_DiscountAmount] CHECK ([DiscountAmount] >= 0),
    CONSTRAINT [CK_Invoice_TaxAmount] CHECK ([TaxAmount] >= 0),
    CONSTRAINT [CK_Invoice_PaidAmount] CHECK ([PaidAmount] >= 0),
    CONSTRAINT [CK_Invoice_DueDate] CHECK ([DueDate] >= [InvoiceDate])
);
GO

-- Add FK from InsuranceClaim to Invoice after Invoice table exists
ALTER TABLE [dbo].[InsuranceClaim]
    ADD [InvoiceId] UNIQUEIDENTIFIER NULL;

ALTER TABLE [dbo].[InsuranceClaim]
    ADD CONSTRAINT [FK_InsuranceClaim_Invoice]
    FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[Invoice]([InvoiceId]);
GO

-- ============================================================
-- TABLE: InvoiceLineItem
-- Why: Each billed service/procedure is a separate line item.
--      This 3NF design allows multiple CPT codes per visit,
--      supports per-line discount/tax, and enables detailed
--      revenue-by-service reporting.
-- ============================================================
CREATE TABLE [dbo].[InvoiceLineItem]
(
    [InvoiceLineItemId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_InvoiceLineItem_Id] DEFAULT (NEWSEQUENTIALID()),
    [InvoiceId]         UNIQUEIDENTIFIER NOT NULL,
    [ServiceCodeId]     UNIQUEIDENTIFIER NOT NULL,
    [Description]       NVARCHAR(500)    NOT NULL,
    [Quantity]          DECIMAL(8,2)     NOT NULL CONSTRAINT [DF_InvoiceLineItem_Quantity] DEFAULT (1),
    [UnitPrice]         DECIMAL(18,2)    NOT NULL,
    [DiscountPercent]   DECIMAL(5,2)     NOT NULL CONSTRAINT [DF_InvoiceLineItem_DiscountPercent] DEFAULT (0),
    [DiscountAmount]    DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_InvoiceLineItem_DiscountAmount] DEFAULT (0),
    [TaxRateId]         UNIQUEIDENTIFIER NULL,
    [TaxAmount]         DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_InvoiceLineItem_TaxAmount] DEFAULT (0),
    [LineTotal]         DECIMAL(18,2)    NOT NULL,   -- (UnitPrice * Quantity) - Discount + Tax
    [Notes]             NVARCHAR(500)    NULL,
    -- Standard audit columns
    [CreatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_InvoiceLineItem_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR(256)    NOT NULL,
    [UpdatedDate]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_InvoiceLineItem_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]         NVARCHAR(256)    NOT NULL,
    [IsDeleted]         BIT              NOT NULL CONSTRAINT [DF_InvoiceLineItem_IsDeleted] DEFAULT (0),
    [RowVersion]        ROWVERSION       NOT NULL,

    CONSTRAINT [PK_InvoiceLineItem] PRIMARY KEY CLUSTERED ([InvoiceLineItemId] ASC),
    CONSTRAINT [FK_InvoiceLineItem_Invoice] FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[Invoice]([InvoiceId]),
    CONSTRAINT [FK_InvoiceLineItem_ServiceCode] FOREIGN KEY ([ServiceCodeId]) REFERENCES [dbo].[ServiceCode]([ServiceCodeId]),
    CONSTRAINT [FK_InvoiceLineItem_TaxRate] FOREIGN KEY ([TaxRateId]) REFERENCES [dbo].[TaxRate]([TaxRateId]),
    CONSTRAINT [CK_InvoiceLineItem_Quantity] CHECK ([Quantity] > 0),
    CONSTRAINT [CK_InvoiceLineItem_UnitPrice] CHECK ([UnitPrice] >= 0),
    CONSTRAINT [CK_InvoiceLineItem_DiscountPercent] CHECK ([DiscountPercent] BETWEEN 0 AND 100),
    CONSTRAINT [CK_InvoiceLineItem_LineTotal] CHECK ([LineTotal] >= 0)
);
GO

-- ============================================================
-- TABLE: Payment
-- Why: Records every payment transaction against an invoice.
--      A single invoice may have multiple payment records
--      (installments, partial payments, insurance + patient
--      co-pay split). Immutable once processed.
-- ============================================================
CREATE TABLE [dbo].[Payment]
(
    [PaymentId]           UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Payment_PaymentId] DEFAULT (NEWSEQUENTIALID()),
    [PaymentNumber]       NVARCHAR(30)     NOT NULL,   -- PAY-2026-000001
    [InvoiceId]           UNIQUEIDENTIFIER NOT NULL,
    [PatientId]           UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [PaymentMethodId]     UNIQUEIDENTIFIER NOT NULL,
    [PaymentDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Payment_PaymentDate] DEFAULT (SYSUTCDATETIME()),
    [Amount]              DECIMAL(18,2)    NOT NULL,
    [CurrencyCode]        NVARCHAR(3)      NOT NULL CONSTRAINT [DF_Payment_CurrencyCode] DEFAULT (N'USD'),
    [TransactionReference] NVARCHAR(200)   NULL,   -- Gateway transaction ID
    [PayerType]           NVARCHAR(20)     NOT NULL,   -- 'Patient', 'Insurance', 'Other'
    [Status]              NVARCHAR(20)     NOT NULL CONSTRAINT [DF_Payment_Status] DEFAULT (N'Pending'),
    -- Status: Pending, Completed, Failed, Reversed, Refunded
    [GatewayResponse]     NVARCHAR(MAX)    NULL,   -- Raw gateway JSON (for reconciliation)
    [ProcessedAt]         DATETIME2(7)     NULL,
    [Notes]               NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Payment_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Payment_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_Payment_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Payment] PRIMARY KEY CLUSTERED ([PaymentId] ASC),
    CONSTRAINT [FK_Payment_Invoice] FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[Invoice]([InvoiceId]),
    CONSTRAINT [FK_Payment_PaymentMethod] FOREIGN KEY ([PaymentMethodId]) REFERENCES [dbo].[PaymentMethod]([PaymentMethodId]),
    CONSTRAINT [UQ_Payment_PaymentNumber] UNIQUE NONCLUSTERED ([PaymentNumber]),
    CONSTRAINT [CK_Payment_Amount] CHECK ([Amount] > 0),
    CONSTRAINT [CK_Payment_Status] CHECK ([Status] IN (N'Pending',N'Completed',N'Failed',N'Reversed',N'Refunded')),
    CONSTRAINT [CK_Payment_PayerType] CHECK ([PayerType] IN (N'Patient',N'Insurance',N'Other'))
);
GO

-- ============================================================
-- TABLE: Refund
-- Why: Records refund transactions issued against a completed
--      payment. Kept separate from Payment to maintain
--      immutability of the original payment record and to
--      support partial refunds.
-- ============================================================
CREATE TABLE [dbo].[Refund]
(
    [RefundId]           UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Refund_RefundId] DEFAULT (NEWSEQUENTIALID()),
    [RefundNumber]       NVARCHAR(30)     NOT NULL,   -- REF-2026-000001
    [PaymentId]          UNIQUEIDENTIFIER NOT NULL,
    [InvoiceId]          UNIQUEIDENTIFIER NOT NULL,
    [RefundDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_Refund_RefundDate] DEFAULT (SYSUTCDATETIME()),
    [Amount]             DECIMAL(18,2)    NOT NULL,
    [Reason]             NVARCHAR(1000)   NOT NULL,
    [Status]             NVARCHAR(20)     NOT NULL CONSTRAINT [DF_Refund_Status] DEFAULT (N'Pending'),
    -- Status: Pending, Approved, Processed, Rejected
    [ProcessedAt]        DATETIME2(7)     NULL,
    [ProcessedBy]        NVARCHAR(256)    NULL,
    [TransactionReference] NVARCHAR(200)  NULL,
    [Notes]              NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_Refund_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]          NVARCHAR(256)    NOT NULL,
    [UpdatedDate]        DATETIME2(7)     NOT NULL CONSTRAINT [DF_Refund_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]          NVARCHAR(256)    NOT NULL,
    [IsDeleted]          BIT              NOT NULL CONSTRAINT [DF_Refund_IsDeleted] DEFAULT (0),
    [RowVersion]         ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Refund] PRIMARY KEY CLUSTERED ([RefundId] ASC),
    CONSTRAINT [FK_Refund_Payment] FOREIGN KEY ([PaymentId]) REFERENCES [dbo].[Payment]([PaymentId]),
    CONSTRAINT [FK_Refund_Invoice] FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[Invoice]([InvoiceId]),
    CONSTRAINT [UQ_Refund_RefundNumber] UNIQUE NONCLUSTERED ([RefundNumber]),
    CONSTRAINT [CK_Refund_Amount] CHECK ([Amount] > 0),
    CONSTRAINT [CK_Refund_Status] CHECK ([Status] IN (N'Pending',N'Approved',N'Processed',N'Rejected'))
);
GO

-- ============================================================
-- TABLE: PaymentPlan
-- Why: Allows patients to pay large balances in installments.
--      Stores the overall plan terms. Individual installments
--      are tracked as regular Payment records linked to this
--      plan for reconciliation.
-- ============================================================
CREATE TABLE [dbo].[PaymentPlan]
(
    [PaymentPlanId]        UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PaymentPlan_Id] DEFAULT (NEWSEQUENTIALID()),
    [PlanNumber]           NVARCHAR(30)     NOT NULL,
    [PatientId]            UNIQUEIDENTIFIER NOT NULL,   -- Ref: PatientDB.Patient
    [InvoiceId]            UNIQUEIDENTIFIER NOT NULL,
    [TotalAmount]          DECIMAL(18,2)    NOT NULL,
    [InstallmentCount]     INT              NOT NULL,
    [InstallmentAmount]    DECIMAL(18,2)    NOT NULL,
    [InterestRate]         DECIMAL(5,4)     NOT NULL CONSTRAINT [DF_PaymentPlan_InterestRate] DEFAULT (0),
    [StartDate]            DATE             NOT NULL,
    [EndDate]              DATE             NOT NULL,
    [Status]               NVARCHAR(20)     NOT NULL CONSTRAINT [DF_PaymentPlan_Status] DEFAULT (N'Active'),
    -- Status: Active, Completed, Defaulted, Cancelled
    [PaidInstallments]     INT              NOT NULL CONSTRAINT [DF_PaymentPlan_PaidInstallments] DEFAULT (0),
    [PaidAmount]           DECIMAL(18,2)    NOT NULL CONSTRAINT [DF_PaymentPlan_PaidAmount] DEFAULT (0),
    [Notes]                NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PaymentPlan_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PaymentPlan_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_PaymentPlan_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PaymentPlan] PRIMARY KEY CLUSTERED ([PaymentPlanId] ASC),
    CONSTRAINT [FK_PaymentPlan_Invoice] FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[Invoice]([InvoiceId]),
    CONSTRAINT [UQ_PaymentPlan_PlanNumber] UNIQUE NONCLUSTERED ([PlanNumber]),
    CONSTRAINT [UQ_PaymentPlan_InvoiceId] UNIQUE NONCLUSTERED ([InvoiceId]),  -- One plan per invoice
    CONSTRAINT [CK_PaymentPlan_TotalAmount] CHECK ([TotalAmount] > 0),
    CONSTRAINT [CK_PaymentPlan_InstallmentCount] CHECK ([InstallmentCount] >= 1),
    CONSTRAINT [CK_PaymentPlan_InterestRate] CHECK ([InterestRate] >= 0 AND [InterestRate] <= 1),
    CONSTRAINT [CK_PaymentPlan_Status] CHECK ([Status] IN (N'Active',N'Completed',N'Defaulted',N'Cancelled')),
    CONSTRAINT [CK_PaymentPlan_Dates] CHECK ([EndDate] > [StartDate])
);
GO

-- ============================================================
-- TABLE: InsuranceClaimLineItem
-- Why: Maps individual invoice line items to the insurance
--      claim for granular adjudication reporting and partial
--      claim approval tracking per service code.
-- ============================================================
CREATE TABLE [dbo].[InsuranceClaimLineItem]
(
    [InsuranceClaimLineItemId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_InsClaimLine_Id] DEFAULT (NEWSEQUENTIALID()),
    [InsuranceClaimId]         UNIQUEIDENTIFIER NOT NULL,
    [InvoiceLineItemId]        UNIQUEIDENTIFIER NOT NULL,
    [BilledAmount]             DECIMAL(18,2)    NOT NULL,
    [AllowedAmount]            DECIMAL(18,2)    NULL,
    [PaidAmount]               DECIMAL(18,2)    NULL CONSTRAINT [DF_InsClaimLine_PaidAmount] DEFAULT (0),
    [AdjustmentAmount]         DECIMAL(18,2)    NULL CONSTRAINT [DF_InsClaimLine_AdjustmentAmount] DEFAULT (0),
    [DenialCode]               NVARCHAR(20)     NULL,
    [DenialReason]             NVARCHAR(500)    NULL,
    [Status]                   NVARCHAR(30)     NOT NULL CONSTRAINT [DF_InsClaimLine_Status] DEFAULT (N'Pending'),
    -- Standard audit columns
    [CreatedDate]              DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsClaimLine_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                NVARCHAR(256)    NOT NULL,
    [UpdatedDate]              DATETIME2(7)     NOT NULL CONSTRAINT [DF_InsClaimLine_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                NVARCHAR(256)    NOT NULL,
    [IsDeleted]                BIT              NOT NULL CONSTRAINT [DF_InsClaimLine_IsDeleted] DEFAULT (0),
    [RowVersion]               ROWVERSION       NOT NULL,

    CONSTRAINT [PK_InsuranceClaimLineItem] PRIMARY KEY CLUSTERED ([InsuranceClaimLineItemId] ASC),
    CONSTRAINT [FK_InsClaimLine_InsuranceClaim] FOREIGN KEY ([InsuranceClaimId]) REFERENCES [dbo].[InsuranceClaim]([InsuranceClaimId]),
    CONSTRAINT [FK_InsClaimLine_InvoiceLineItem] FOREIGN KEY ([InvoiceLineItemId]) REFERENCES [dbo].[InvoiceLineItem]([InvoiceLineItemId]),
    CONSTRAINT [CK_InsClaimLine_BilledAmount] CHECK ([BilledAmount] >= 0)
);
GO

PRINT 'BillingDB tables created successfully.';
GO
