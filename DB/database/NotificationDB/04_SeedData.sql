-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Notification Management
-- Database:     NotificationDB
-- Script:       04_SeedData.sql
-- Description:  Seeds all lookup tables (channels, event
--               types, templates) and inserts sample
--               notification records across all channels.
-- ============================================================

USE [NotificationDB];
GO

SET NOCOUNT ON;
GO

-- ============================================================
-- SEED: NotificationChannel
-- ============================================================
INSERT INTO [dbo].[NotificationChannel] ([ChannelCode], [ChannelName], [Description], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    (N'EMAIL',    N'Email',             N'Email via SMTP/SendGrid/SES',                1, N'system', N'system'),
    (N'SMS',      N'SMS',               N'Short Message Service via Twilio/Vonage',    1, N'system', N'system'),
    (N'PUSH',     N'Push Notification', N'Mobile push via FCM / APNs',                1, N'system', N'system'),
    (N'INAPP',    N'In-App',            N'Portal notification bell/inbox',             1, N'system', N'system'),
    (N'WHATSAPP', N'WhatsApp',          N'WhatsApp Business API messages',             1, N'system', N'system');
GO

-- ============================================================
-- SEED: NotificationEventType
-- ============================================================
INSERT INTO [dbo].[NotificationEventType] ([EventCode], [EventName], [Description], [DefaultChannels], [IsActive], [CreatedBy], [UpdatedBy])
VALUES
    -- Appointment lifecycle
    (N'APPT_BOOKED',        N'Appointment Booked',              N'Sent when a new appointment is booked',                       N'EMAIL,SMS,INAPP', 1, N'system', N'system'),
    (N'APPT_CONFIRMED',     N'Appointment Confirmed',           N'Sent when appointment is confirmed',                          N'EMAIL,SMS',       1, N'system', N'system'),
    (N'APPT_REMINDER_24H',  N'Appointment Reminder (24 hours)', N'Sent 24 hours before appointment',                            N'EMAIL,SMS,PUSH',  1, N'system', N'system'),
    (N'APPT_REMINDER_2H',   N'Appointment Reminder (2 hours)',  N'Sent 2 hours before appointment',                             N'SMS,PUSH',        1, N'system', N'system'),
    (N'APPT_CANCELLED',     N'Appointment Cancelled',           N'Sent when appointment is cancelled',                          N'EMAIL,SMS,INAPP', 1, N'system', N'system'),
    (N'APPT_RESCHEDULED',   N'Appointment Rescheduled',         N'Sent when appointment is rescheduled',                        N'EMAIL,SMS,INAPP', 1, N'system', N'system'),
    (N'APPT_COMPLETED',     N'Appointment Completed',           N'Sent after appointment completes - includes feedback link',   N'EMAIL,INAPP',     1, N'system', N'system'),
    (N'APPT_NO_SHOW',       N'Appointment No-Show',             N'Sent when patient misses appointment',                        N'EMAIL,INAPP',     1, N'system', N'system'),
    (N'APPT_SLOT_AVAIL',    N'Waiting List Slot Available',     N'Sent when a slot opens matching waiting list request',        N'EMAIL,SMS,PUSH',  1, N'system', N'system'),
    -- Billing
    (N'INVOICE_ISSUED',     N'Invoice Issued',                  N'New invoice created and sent to patient',                     N'EMAIL,INAPP',     1, N'system', N'system'),
    (N'PAYMENT_RECEIVED',   N'Payment Received',                N'Confirmation of successful payment',                          N'EMAIL,INAPP',     1, N'system', N'system'),
    (N'PAYMENT_OVERDUE',    N'Payment Overdue',                 N'Invoice past due date reminder',                              N'EMAIL,SMS',       1, N'system', N'system'),
    (N'REFUND_PROCESSED',   N'Refund Processed',                N'Confirmation of issued refund',                               N'EMAIL,INAPP',     1, N'system', N'system'),
    -- Account & Security
    (N'WELCOME',            N'Welcome Message',                 N'Sent on successful account registration',                     N'EMAIL',           1, N'system', N'system'),
    (N'EMAIL_VERIFY',       N'Email Verification',              N'Verify email address during registration',                    N'EMAIL',           1, N'system', N'system'),
    (N'PASSWORD_RESET',     N'Password Reset',                  N'Password reset link email',                                   N'EMAIL',           1, N'system', N'system'),
    (N'LOGIN_ALERT',        N'New Login Alert',                 N'Alert on login from new device or location',                  N'EMAIL,PUSH',      1, N'system', N'system'),
    (N'MFA_CODE',           N'MFA Verification Code',           N'One-time code for MFA verification',                          N'SMS,EMAIL',       1, N'system', N'system'),
    -- Clinical
    (N'LAB_RESULT_READY',   N'Lab Results Ready',               N'Patient lab results are available in portal',                 N'EMAIL,SMS,INAPP', 1, N'system', N'system'),
    (N'PRESCRIPTION_READY', N'Prescription Ready',              N'Prescription is ready for pickup',                            N'SMS,INAPP',       1, N'system', N'system'),
    (N'FOLLOWUP_DUE',       N'Follow-Up Due',                   N'Reminder that a scheduled follow-up is overdue',              N'EMAIL,INAPP',     1, N'system', N'system');
GO

-- ============================================================
-- SEED: NotificationTemplate (Email + SMS for key events)
-- ============================================================
DECLARE @EmailChannelId   UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'EMAIL');
DECLARE @SmsChannelId     UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'SMS');
DECLARE @InAppChannelId   UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'INAPP');
DECLARE @PushChannelId    UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'PUSH');

DECLARE @EvtBooked    UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'APPT_BOOKED');
DECLARE @EvtRemind24  UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'APPT_REMINDER_24H');
DECLARE @EvtCancelled UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'APPT_CANCELLED');
DECLARE @EvtPwdReset  UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'PASSWORD_RESET');
DECLARE @EvtMfa       UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'MFA_CODE');
DECLARE @EvtWelcome   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'WELCOME');
DECLARE @EvtInvoice   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'INVOICE_ISSUED');
DECLARE @EvtPayment   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'PAYMENT_RECEIVED');

INSERT INTO [dbo].[NotificationTemplate]
    ([NotificationEventTypeId], [NotificationChannelId], [LanguageCode],
     [TemplateName], [SubjectTemplate], [BodyTemplate], [PushTitleTemplate],
     [IsActive], [CreatedBy], [UpdatedBy])
VALUES
-- Appointment Booked - Email
(@EvtBooked, @EmailChannelId, N'en-US',
 N'Appointment Booked - Email',
 N'Your appointment is confirmed – {{AppointmentNumber}}',
 N'Dear {{PatientFirstName}},

Your appointment has been successfully booked.

Appointment Reference: {{AppointmentNumber}}
Doctor: {{DoctorTitle}} {{DoctorLastName}}
Date: {{AppointmentDate}}
Time: {{AppointmentStartTime}}
Type: {{AppointmentType}}
Location: {{ClinicName}}, {{RoomNumber}}

Please arrive 10 minutes early for check-in. Bring your insurance card and a photo ID.

To cancel or reschedule, visit your patient portal or call us at {{ClinicPhone}}.

Thank you for choosing {{ClinicName}}.
{{ClinicAddress}}',
 NULL, 1, N'system', N'system'),

-- Appointment Booked - SMS
(@EvtBooked, @SmsChannelId, N'en-US',
 N'Appointment Booked - SMS',
 NULL,
 N'{{ClinicName}}: Appt confirmed for {{PatientFirstName}} on {{AppointmentDate}} at {{AppointmentStartTime}} with {{DoctorTitle}} {{DoctorLastName}}. Ref: {{AppointmentNumber}}. Reply STOP to opt out.',
 NULL, 1, N'system', N'system'),

-- 24-Hour Reminder - Email
(@EvtRemind24, @EmailChannelId, N'en-US',
 N'Appointment Reminder 24h - Email',
 N'Reminder: Your appointment tomorrow – {{AppointmentNumber}}',
 N'Dear {{PatientFirstName}},

This is a friendly reminder of your appointment tomorrow.

Appointment Reference: {{AppointmentNumber}}
Doctor: {{DoctorTitle}} {{DoctorLastName}}
Date: {{AppointmentDate}}
Time: {{AppointmentStartTime}}

If you need to cancel or reschedule, please do so at least 2 hours in advance via {{PatientPortalUrl}}.

See you tomorrow!
{{ClinicName}} Team',
 NULL, 1, N'system', N'system'),

-- 24-Hour Reminder - SMS
(@EvtRemind24, @SmsChannelId, N'en-US',
 N'Appointment Reminder 24h - SMS',
 NULL,
 N'Reminder: {{PatientFirstName}}, your appt with {{DoctorTitle}} {{DoctorLastName}} is tomorrow {{AppointmentDate}} at {{AppointmentStartTime}}. {{ClinicName}}. Reply STOP to opt out.',
 NULL, 1, N'system', N'system'),

-- 24-Hour Reminder - Push
(@EvtRemind24, @PushChannelId, N'en-US',
 N'Appointment Reminder 24h - Push',
 NULL,
 N'Your appointment with {{DoctorTitle}} {{DoctorLastName}} is tomorrow at {{AppointmentStartTime}}. Tap to view details.',
 N'Appointment Reminder', 1, N'system', N'system'),

-- Appointment Cancelled - Email
(@EvtCancelled, @EmailChannelId, N'en-US',
 N'Appointment Cancelled - Email',
 N'Your appointment {{AppointmentNumber}} has been cancelled',
 N'Dear {{PatientFirstName}},

Your appointment has been cancelled.

Appointment Reference: {{AppointmentNumber}}
Original Date: {{AppointmentDate}} at {{AppointmentStartTime}}
Cancelled by: {{CancelledBy}}
Reason: {{CancellationReason}}

To book a new appointment, please visit {{PatientPortalUrl}} or call {{ClinicPhone}}.

We apologize for any inconvenience.
{{ClinicName}} Team',
 NULL, 1, N'system', N'system'),

-- Password Reset - Email
(@EvtPwdReset, @EmailChannelId, N'en-US',
 N'Password Reset - Email',
 N'Reset your {{ClinicName}} account password',
 N'Dear {{FirstName}},

We received a request to reset your password. Click the link below to set a new password. This link expires in 30 minutes.

{{PasswordResetUrl}}

If you did not request a password reset, please ignore this email or contact support at {{SupportEmail}}.

{{ClinicName}} Security Team',
 NULL, 1, N'system', N'system'),

-- MFA Code - SMS
(@EvtMfa, @SmsChannelId, N'en-US',
 N'MFA Code - SMS',
 NULL,
 N'{{ClinicName}} security code: {{MfaCode}}. Valid for 10 minutes. Do not share this code with anyone.',
 NULL, 1, N'system', N'system'),

-- MFA Code - Email
(@EvtMfa, @EmailChannelId, N'en-US',
 N'MFA Code - Email',
 N'Your {{ClinicName}} verification code',
 N'Dear {{FirstName}},

Your one-time verification code is: {{MfaCode}}

This code expires in 10 minutes. If you did not initiate this request, please contact support immediately.

{{ClinicName}} Security Team',
 NULL, 1, N'system', N'system'),

-- Welcome - Email
(@EvtWelcome, @EmailChannelId, N'en-US',
 N'Welcome - Email',
 N'Welcome to {{ClinicName}} – Your account is ready',
 N'Dear {{FirstName}},

Welcome to {{ClinicName}}! Your account has been created successfully.

Username: {{Username}}
Portal: {{PatientPortalUrl}}

With your account you can:
- Book and manage appointments
- View your medical records
- Access billing and invoices
- Communicate with your care team

Please verify your email by clicking: {{EmailVerificationUrl}}

{{ClinicName}} Team',
 NULL, 1, N'system', N'system'),

-- Invoice Issued - Email
(@EvtInvoice, @EmailChannelId, N'en-US',
 N'Invoice Issued - Email',
 N'Invoice {{InvoiceNumber}} – Amount due: {{PatientDueAmount}}',
 N'Dear {{PatientFirstName}},

A new invoice has been generated for your recent visit.

Invoice Number: {{InvoiceNumber}}
Appointment Date: {{AppointmentDate}}
Total Amount: {{TotalAmount}}
Insurance Covered: {{InsuranceCoveredAmount}}
Your Balance: {{PatientDueAmount}}
Due Date: {{DueDate}}

Pay online: {{PaymentPortalUrl}}
To discuss payment plans, call us at {{BillingPhone}}.

{{ClinicName}} Billing Department',
 NULL, 1, N'system', N'system'),

-- Payment Received - Email
(@EvtPayment, @EmailChannelId, N'en-US',
 N'Payment Received - Email',
 N'Payment confirmation – {{PaymentNumber}}',
 N'Dear {{PatientFirstName}},

We have received your payment. Thank you!

Payment Reference: {{PaymentNumber}}
Invoice Number: {{InvoiceNumber}}
Amount Paid: {{PaymentAmount}}
Payment Date: {{PaymentDate}}
Payment Method: {{PaymentMethod}}
Remaining Balance: {{OutstandingAmount}}

Please retain this as your receipt.

{{ClinicName}} Billing Department',
 NULL, 1, N'system', N'system');
GO

-- ============================================================
-- SEED: Sample Notifications
-- ============================================================
DECLARE @EmailCh  UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'EMAIL');
DECLARE @SmsCh    UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'SMS');
DECLARE @InAppCh  UNIQUEIDENTIFIER = (SELECT [NotificationChannelId] FROM [dbo].[NotificationChannel] WHERE [ChannelCode] = N'INAPP');

DECLARE @EvtBkd   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'APPT_BOOKED');
DECLARE @EvtR24   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'APPT_REMINDER_24H');
DECLARE @EvtInv   UNIQUEIDENTIFIER = (SELECT [NotificationEventTypeId] FROM [dbo].[NotificationEventType] WHERE [EventCode] = N'INVOICE_ISSUED');

DECLARE @TplBookedEmail UNIQUEIDENTIFIER = (SELECT [NotificationTemplateId] FROM [dbo].[NotificationTemplate] WHERE [TemplateName] = N'Appointment Booked - Email');
DECLARE @TplRemindSms   UNIQUEIDENTIFIER = (SELECT [NotificationTemplateId] FROM [dbo].[NotificationTemplate] WHERE [TemplateName] = N'Appointment Reminder 24h - SMS');

DECLARE @UserIdA UNIQUEIDENTIFIER = NEWID();
DECLARE @UserIdB UNIQUEIDENTIFIER = NEWID();
DECLARE @AptRefA UNIQUEIDENTIFIER = NEWID();

DECLARE @Notif1Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Notif2Id UNIQUEIDENTIFIER = NEWID();
DECLARE @Notif3Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO [dbo].[Notification]
    ([NotificationId], [NotificationNumber], [RecipientUserId],
     [RecipientEmail], [RecipientPhone],
     [NotificationEventTypeId], [NotificationChannelId], [NotificationTemplateId],
     [Subject], [Body],
     [RelatedEntityType], [RelatedEntityId],
     [ScheduledAt], [SentAt],
     [Priority], [Status], [RetryCount], [MaxRetries],
     [CreatedBy], [UpdatedBy])
VALUES
    -- Delivered email notification
    (@Notif1Id, N'NTF-000001', @UserIdA,
     N'john.doe@email.com', NULL,
     @EvtBkd, @EmailCh, @TplBookedEmail,
     N'Your appointment is confirmed – APT-000001',
     N'Dear John, Your appointment has been successfully booked. Ref: APT-000001. Dr. Smith, 2026-07-15 at 09:00. Room 301.',
     N'Appointment', @AptRefA,
     N'2026-07-10 14:05:00', N'2026-07-10 14:06:12',
     3, N'Delivered', 0, 3,
     N'system', N'system'),

    -- Delivered SMS reminder
    (@Notif2Id, N'NTF-000002', @UserIdA,
     NULL, N'+1-555-0201',
     @EvtR24, @SmsCh, @TplRemindSms,
     NULL,
     N'Reminder: John, your appt with Dr. Smith is tomorrow 2026-07-15 at 09:00. HealthCare Clinic. Reply STOP to opt out.',
     N'Appointment', @AptRefA,
     N'2026-07-14 09:00:00', N'2026-07-14 09:00:34',
     3, N'Delivered', 0, 3,
     N'system', N'system'),

    -- Queued invoice notification
    (@Notif3Id, N'NTF-000003', @UserIdA,
     N'john.doe@email.com', NULL,
     @EvtInv, @EmailCh, NULL,
     N'Invoice INV-2026-000001 – Amount due: $131.00',
     N'Dear John, Invoice INV-2026-000001 for your visit on 2026-07-15. Your balance: $131.00. Due: 2026-08-14.',
     N'Invoice', NEWID(),
     N'2026-07-15 14:00:00', NULL,
     3, N'Queued', 0, 3,
     N'system', N'system');
GO

-- ============================================================
-- SEED: Delivery Log for delivered notifications
-- ============================================================
DECLARE @N1 UNIQUEIDENTIFIER = (SELECT [NotificationId] FROM [dbo].[Notification] WHERE [NotificationNumber] = N'NTF-000001');
DECLARE @N2 UNIQUEIDENTIFIER = (SELECT [NotificationId] FROM [dbo].[Notification] WHERE [NotificationNumber] = N'NTF-000002');

INSERT INTO [dbo].[NotificationDeliveryLog]
    ([NotificationId], [AttemptNumber], [AttemptedAt], [DeliveredAt], [Outcome],
     [GatewayMessageId], [GatewayResponse], [CreatedBy], [UpdatedBy])
VALUES
    (@N1, 1, N'2026-07-10 14:06:10', N'2026-07-10 14:06:12', N'Delivered',
     N'SG-MSG-4412399', N'{"status":"delivered","timestamp":"2026-07-10T14:06:12Z"}',
     N'system', N'system'),
    (@N2, 1, N'2026-07-14 09:00:30', N'2026-07-14 09:00:34', N'Delivered',
     N'TWL-SM-7788994', N'{"status":"delivered","to":"+15550201"}',
     N'system', N'system');
GO

-- ============================================================
-- SEED: InApp Notifications
-- ============================================================
DECLARE @Notif1 UNIQUEIDENTIFIER = (SELECT [NotificationId] FROM [dbo].[Notification] WHERE [NotificationNumber] = N'NTF-000001');
DECLARE @UserA  UNIQUEIDENTIFIER = (SELECT [RecipientUserId] FROM [dbo].[Notification] WHERE [NotificationNumber] = N'NTF-000001');

INSERT INTO [dbo].[InAppNotification]
    ([NotificationId], [RecipientUserId], [Title], [Message], [ActionUrl], [IconType],
     [IsRead], [ReadAt], [CreatedBy], [UpdatedBy])
VALUES
    (@Notif1, @UserA,
     N'Appointment Confirmed',
     N'Your appointment with Dr. Smith on July 15 at 9:00 AM has been confirmed. Reference: APT-000001.',
     N'/appointments/APT-000001',
     N'appointment',
     1, N'2026-07-11 08:30:00', N'system', N'system');
GO

PRINT 'NotificationDB seed data inserted successfully.';
GO
