-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Notification Management
-- Database:     NotificationDB
-- Script:       02_CreateTables.sql
-- Description:  All notification domain tables normalized to
--               3NF. Covers channel types, event types,
--               templates, notification queue, delivery log,
--               user preferences, and opt-out management.
-- ============================================================

USE [NotificationDB];
GO

-- ============================================================
-- TABLE: NotificationChannel  (Lookup)
-- Why: Enumerates supported delivery channels (Email, SMS,
--      Push, InApp). Enables per-channel routing logic and
--      per-user channel preference management.
-- ============================================================
CREATE TABLE [dbo].[NotificationChannel]
(
    [NotificationChannelId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NotificationChannel_Id] DEFAULT (NEWSEQUENTIALID()),
    [ChannelCode]           NVARCHAR(20)     NOT NULL,
    [ChannelName]           NVARCHAR(100)    NOT NULL,
    [Description]           NVARCHAR(500)    NULL,
    [IsActive]              BIT              NOT NULL CONSTRAINT [DF_NotificationChannel_IsActive] DEFAULT (1),
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationChannel_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationChannel_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_NotificationChannel_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_NotificationChannel] PRIMARY KEY CLUSTERED ([NotificationChannelId] ASC),
    CONSTRAINT [UQ_NotificationChannel_ChannelCode] UNIQUE NONCLUSTERED ([ChannelCode])
);
GO

-- ============================================================
-- TABLE: NotificationEventType  (Lookup)
-- Why: Defines each business event that triggers a notification
--      (e.g., AppointmentBooked, AppointmentReminder24h).
--      Decouples event definition from template content,
--      allowing templates to be updated without code changes.
-- ============================================================
CREATE TABLE [dbo].[NotificationEventType]
(
    [NotificationEventTypeId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NotificationEventType_Id] DEFAULT (NEWSEQUENTIALID()),
    [EventCode]               NVARCHAR(50)     NOT NULL,
    [EventName]               NVARCHAR(200)    NOT NULL,
    [Description]             NVARCHAR(1000)   NULL,
    [DefaultChannels]         NVARCHAR(200)    NULL,   -- Comma-separated channel codes
    [IsActive]                BIT              NOT NULL CONSTRAINT [DF_NotificationEventType_IsActive] DEFAULT (1),
    [CreatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotifEventType_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]               NVARCHAR(256)    NOT NULL,
    [UpdatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotifEventType_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]               NVARCHAR(256)    NOT NULL,
    [IsDeleted]               BIT              NOT NULL CONSTRAINT [DF_NotifEventType_IsDeleted] DEFAULT (0),
    [RowVersion]              ROWVERSION       NOT NULL,

    CONSTRAINT [PK_NotificationEventType] PRIMARY KEY CLUSTERED ([NotificationEventTypeId] ASC),
    CONSTRAINT [UQ_NotificationEventType_EventCode] UNIQUE NONCLUSTERED ([EventCode])
);
GO

-- ============================================================
-- TABLE: NotificationTemplate
-- Why: Stores channel-specific message templates with
--      Handlebars/Mustache-style variable placeholders
--      ({{PatientName}}, {{AppointmentDate}}). One template
--      per event-type + channel combination. Supports
--      multi-language via the LanguageCode column.
-- ============================================================
CREATE TABLE [dbo].[NotificationTemplate]
(
    [NotificationTemplateId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NotificationTemplate_Id] DEFAULT (NEWSEQUENTIALID()),
    [NotificationEventTypeId] UNIQUEIDENTIFIER NOT NULL,
    [NotificationChannelId]   UNIQUEIDENTIFIER NOT NULL,
    [LanguageCode]            NVARCHAR(10)     NOT NULL CONSTRAINT [DF_NotificationTemplate_Lang] DEFAULT (N'en-US'),
    [TemplateName]            NVARCHAR(200)    NOT NULL,
    [SubjectTemplate]         NVARCHAR(500)    NULL,    -- Email subject line (N/A for SMS/Push)
    [BodyTemplate]            NVARCHAR(MAX)    NOT NULL, -- Full message body with placeholders
    [PushTitleTemplate]       NVARCHAR(200)    NULL,    -- Push notification title
    [IsActive]                BIT              NOT NULL CONSTRAINT [DF_NotificationTemplate_IsActive] DEFAULT (1),
    [Version]                 INT              NOT NULL CONSTRAINT [DF_NotificationTemplate_Version] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationTemplate_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]               NVARCHAR(256)    NOT NULL,
    [UpdatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationTemplate_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]               NVARCHAR(256)    NOT NULL,
    [IsDeleted]               BIT              NOT NULL CONSTRAINT [DF_NotificationTemplate_IsDeleted] DEFAULT (0),
    [RowVersion]              ROWVERSION       NOT NULL,

    CONSTRAINT [PK_NotificationTemplate] PRIMARY KEY CLUSTERED ([NotificationTemplateId] ASC),
    CONSTRAINT [FK_NotificationTemplate_EventType] FOREIGN KEY ([NotificationEventTypeId]) REFERENCES [dbo].[NotificationEventType]([NotificationEventTypeId]),
    CONSTRAINT [FK_NotificationTemplate_Channel] FOREIGN KEY ([NotificationChannelId]) REFERENCES [dbo].[NotificationChannel]([NotificationChannelId]),
    CONSTRAINT [UQ_NotificationTemplate_EventChannelLang] UNIQUE NONCLUSTERED ([NotificationEventTypeId], [NotificationChannelId], [LanguageCode])
);
GO

-- ============================================================
-- TABLE: Notification
-- Why: The core dispatch record for every notification sent
--      or scheduled. Captures recipient, rendered content,
--      scheduling time, and current delivery state.
--      Immutable once sent — updates go to NotificationLog.
-- ============================================================
CREATE TABLE [dbo].[Notification]
(
    [NotificationId]          UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Notification_Id] DEFAULT (NEWSEQUENTIALID()),
    [NotificationNumber]      NVARCHAR(30)     NOT NULL,   -- NTF-000001
    [RecipientUserId]         UNIQUEIDENTIFIER NOT NULL,   -- Ref: AuthDB.User
    [RecipientEmail]          NVARCHAR(320)    NULL,
    [RecipientPhone]          NVARCHAR(20)     NULL,
    [RecipientDeviceToken]    NVARCHAR(512)    NULL,       -- FCM/APNs token for push
    [NotificationEventTypeId] UNIQUEIDENTIFIER NOT NULL,
    [NotificationChannelId]   UNIQUEIDENTIFIER NOT NULL,
    [NotificationTemplateId]  UNIQUEIDENTIFIER NULL,
    [Subject]                 NVARCHAR(500)    NULL,       -- Rendered subject
    [Body]                    NVARCHAR(MAX)    NOT NULL,   -- Rendered body (after template merge)
    [RelatedEntityType]       NVARCHAR(50)     NULL,       -- 'Appointment', 'Invoice', 'User'
    [RelatedEntityId]         UNIQUEIDENTIFIER NULL,       -- ID in source microservice
    [ScheduledAt]             DATETIME2(7)     NOT NULL,
    [SentAt]                  DATETIME2(7)     NULL,
    [ExpiresAt]               DATETIME2(7)     NULL,
    [Priority]                TINYINT          NOT NULL CONSTRAINT [DF_Notification_Priority] DEFAULT (3),
    -- 1=Critical, 2=High, 3=Normal, 4=Low
    [Status]                  NVARCHAR(20)     NOT NULL CONSTRAINT [DF_Notification_Status] DEFAULT (N'Queued'),
    -- Status: Queued, Sending, Sent, Delivered, Failed, Cancelled, Expired
    [RetryCount]              INT              NOT NULL CONSTRAINT [DF_Notification_RetryCount] DEFAULT (0),
    [MaxRetries]              INT              NOT NULL CONSTRAINT [DF_Notification_MaxRetries] DEFAULT (3),
    [LastError]               NVARCHAR(2000)   NULL,
    -- Standard audit columns
    [CreatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_Notification_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]               NVARCHAR(256)    NOT NULL,
    [UpdatedDate]             DATETIME2(7)     NOT NULL CONSTRAINT [DF_Notification_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]               NVARCHAR(256)    NOT NULL,
    [IsDeleted]               BIT              NOT NULL CONSTRAINT [DF_Notification_IsDeleted] DEFAULT (0),
    [RowVersion]              ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Notification] PRIMARY KEY CLUSTERED ([NotificationId] ASC),
    CONSTRAINT [FK_Notification_EventType] FOREIGN KEY ([NotificationEventTypeId]) REFERENCES [dbo].[NotificationEventType]([NotificationEventTypeId]),
    CONSTRAINT [FK_Notification_Channel] FOREIGN KEY ([NotificationChannelId]) REFERENCES [dbo].[NotificationChannel]([NotificationChannelId]),
    CONSTRAINT [FK_Notification_Template] FOREIGN KEY ([NotificationTemplateId]) REFERENCES [dbo].[NotificationTemplate]([NotificationTemplateId]),
    CONSTRAINT [UQ_Notification_NotificationNumber] UNIQUE NONCLUSTERED ([NotificationNumber]),
    CONSTRAINT [CK_Notification_Status] CHECK ([Status] IN (N'Queued',N'Sending',N'Sent',N'Delivered',N'Failed',N'Cancelled',N'Expired')),
    CONSTRAINT [CK_Notification_Priority] CHECK ([Priority] BETWEEN 1 AND 4),
    CONSTRAINT [CK_Notification_RetryCount] CHECK ([RetryCount] >= 0)
);
GO

-- ============================================================
-- TABLE: NotificationDeliveryLog
-- Why: Immutable record of every delivery attempt for a
--      notification. Supports retry diagnosis, SLA
--      measurement, and carrier/gateway response auditing.
-- ============================================================
CREATE TABLE [dbo].[NotificationDeliveryLog]
(
    [NotificationDeliveryLogId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NotifDeliveryLog_Id] DEFAULT (NEWSEQUENTIALID()),
    [NotificationId]            UNIQUEIDENTIFIER NOT NULL,
    [AttemptNumber]             INT              NOT NULL,
    [AttemptedAt]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotifDeliveryLog_AttemptedAt] DEFAULT (SYSUTCDATETIME()),
    [DeliveredAt]               DATETIME2(7)     NULL,
    [Outcome]                   NVARCHAR(20)     NOT NULL,   -- 'Sent', 'Delivered', 'Bounced', 'Failed'
    [GatewayMessageId]          NVARCHAR(200)    NULL,       -- External message ID
    [GatewayResponse]           NVARCHAR(2000)   NULL,
    [ErrorCode]                 NVARCHAR(50)     NULL,
    [ErrorMessage]              NVARCHAR(1000)   NULL,
    -- Standard audit columns
    [CreatedDate]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotifDeliveryLog_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                 NVARCHAR(256)    NOT NULL,
    [UpdatedDate]               DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotifDeliveryLog_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                 NVARCHAR(256)    NOT NULL,
    [IsDeleted]                 BIT              NOT NULL CONSTRAINT [DF_NotifDeliveryLog_IsDeleted] DEFAULT (0),
    [RowVersion]                ROWVERSION       NOT NULL,

    CONSTRAINT [PK_NotificationDeliveryLog] PRIMARY KEY CLUSTERED ([NotificationDeliveryLogId] ASC),
    CONSTRAINT [FK_NotifDeliveryLog_Notification] FOREIGN KEY ([NotificationId]) REFERENCES [dbo].[Notification]([NotificationId]),
    CONSTRAINT [CK_NotifDeliveryLog_Outcome] CHECK ([Outcome] IN (N'Sent',N'Delivered',N'Bounced',N'Failed',N'Filtered'))
);
GO

-- ============================================================
-- TABLE: UserNotificationPreference
-- Why: Stores each user's opt-in/opt-out settings per
--      channel and event type. HIPAA requires that patients
--      control how they receive health communications.
-- ============================================================
CREATE TABLE [dbo].[UserNotificationPreference]
(
    [UserNotificationPreferenceId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_UserNotifPref_Id] DEFAULT (NEWSEQUENTIALID()),
    [UserId]                       UNIQUEIDENTIFIER NOT NULL,   -- Ref: AuthDB.User
    [NotificationChannelId]        UNIQUEIDENTIFIER NOT NULL,
    [NotificationEventTypeId]      UNIQUEIDENTIFIER NOT NULL,
    [IsEnabled]                    BIT              NOT NULL CONSTRAINT [DF_UserNotifPref_IsEnabled] DEFAULT (1),
    [QuietHoursStart]              TIME(0)          NULL,        -- e.g., 22:00
    [QuietHoursEnd]                TIME(0)          NULL,        -- e.g., 07:00
    -- Standard audit columns
    [CreatedDate]                  DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserNotifPref_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                    NVARCHAR(256)    NOT NULL,
    [UpdatedDate]                  DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserNotifPref_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                    NVARCHAR(256)    NOT NULL,
    [IsDeleted]                    BIT              NOT NULL CONSTRAINT [DF_UserNotifPref_IsDeleted] DEFAULT (0),
    [RowVersion]                   ROWVERSION       NOT NULL,

    CONSTRAINT [PK_UserNotificationPreference] PRIMARY KEY CLUSTERED ([UserNotificationPreferenceId] ASC),
    CONSTRAINT [FK_UserNotifPref_Channel] FOREIGN KEY ([NotificationChannelId]) REFERENCES [dbo].[NotificationChannel]([NotificationChannelId]),
    CONSTRAINT [FK_UserNotifPref_EventType] FOREIGN KEY ([NotificationEventTypeId]) REFERENCES [dbo].[NotificationEventType]([NotificationEventTypeId]),
    CONSTRAINT [UQ_UserNotifPref_UserChannelEvent] UNIQUE NONCLUSTERED ([UserId], [NotificationChannelId], [NotificationEventTypeId])
);
GO

-- ============================================================
-- TABLE: NotificationOptOut
-- Why: Tracks global or per-channel unsubscribe requests.
--      Required for CAN-SPAM / TCPA compliance. A record here
--      overrides any preference setting.
-- ============================================================
CREATE TABLE [dbo].[NotificationOptOut]
(
    [NotificationOptOutId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NotificationOptOut_Id] DEFAULT (NEWSEQUENTIALID()),
    [UserId]                UNIQUEIDENTIFIER NOT NULL,   -- Ref: AuthDB.User
    [NotificationChannelId] UNIQUEIDENTIFIER NULL,       -- NULL = opt-out from ALL channels
    [OptedOutAt]            DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationOptOut_OptedOutAt] DEFAULT (SYSUTCDATETIME()),
    [Reason]                NVARCHAR(500)    NULL,
    [OptedBackInAt]         DATETIME2(7)     NULL,
    [IsActive]              BIT              NOT NULL CONSTRAINT [DF_NotificationOptOut_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationOptOut_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]             NVARCHAR(256)    NOT NULL,
    [UpdatedDate]           DATETIME2(7)     NOT NULL CONSTRAINT [DF_NotificationOptOut_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]             NVARCHAR(256)    NOT NULL,
    [IsDeleted]             BIT              NOT NULL CONSTRAINT [DF_NotificationOptOut_IsDeleted] DEFAULT (0),
    [RowVersion]            ROWVERSION       NOT NULL,

    CONSTRAINT [PK_NotificationOptOut] PRIMARY KEY CLUSTERED ([NotificationOptOutId] ASC),
    CONSTRAINT [FK_NotificationOptOut_Channel] FOREIGN KEY ([NotificationChannelId]) REFERENCES [dbo].[NotificationChannel]([NotificationChannelId])
);
GO

-- ============================================================
-- TABLE: InAppNotification
-- Why: Stores in-application bell-icon notifications visible
--      in the patient/doctor portal. Unlike email/SMS, these
--      persist until read and support actionable deep links.
-- ============================================================
CREATE TABLE [dbo].[InAppNotification]
(
    [InAppNotificationId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_InAppNotification_Id] DEFAULT (NEWSEQUENTIALID()),
    [NotificationId]      UNIQUEIDENTIFIER NOT NULL,
    [RecipientUserId]     UNIQUEIDENTIFIER NOT NULL,   -- Ref: AuthDB.User
    [Title]               NVARCHAR(200)    NOT NULL,
    [Message]             NVARCHAR(2000)   NOT NULL,
    [ActionUrl]           NVARCHAR(1000)   NULL,        -- Deep link URL
    [IconType]            NVARCHAR(50)     NULL,        -- 'appointment', 'billing', 'alert'
    [IsRead]              BIT              NOT NULL CONSTRAINT [DF_InAppNotification_IsRead] DEFAULT (0),
    [ReadAt]              DATETIME2(7)     NULL,
    [ExpiresAt]           DATETIME2(7)     NULL,
    -- Standard audit columns
    [CreatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_InAppNotification_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]           NVARCHAR(256)    NOT NULL,
    [UpdatedDate]         DATETIME2(7)     NOT NULL CONSTRAINT [DF_InAppNotification_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]           NVARCHAR(256)    NOT NULL,
    [IsDeleted]           BIT              NOT NULL CONSTRAINT [DF_InAppNotification_IsDeleted] DEFAULT (0),
    [RowVersion]          ROWVERSION       NOT NULL,

    CONSTRAINT [PK_InAppNotification] PRIMARY KEY CLUSTERED ([InAppNotificationId] ASC),
    CONSTRAINT [FK_InAppNotification_Notification] FOREIGN KEY ([NotificationId]) REFERENCES [dbo].[Notification]([NotificationId])
);
GO

PRINT 'NotificationDB tables created successfully.';
GO
