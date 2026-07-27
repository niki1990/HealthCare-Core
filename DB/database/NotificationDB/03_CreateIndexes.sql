-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Notification Management
-- Database:     NotificationDB
-- Script:       03_CreateIndexes.sql
-- Description:  Performance indexes covering notification
--               dispatch queue processing, delivery tracking,
--               user preference lookups, unread in-app
--               notifications, and retry job queries.
-- ============================================================

USE [NotificationDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- Notification table indexes  (high insert/update volume)
-- --------------------------------------------------------

-- Dispatch queue: pending notifications ordered by priority and schedule
CREATE NONCLUSTERED INDEX [IX_Notification_Status_ScheduledAt_Priority]
    ON [dbo].[Notification] ([Status], [ScheduledAt], [Priority])
    INCLUDE ([NotificationId], [RecipientUserId], [NotificationChannelId], [RetryCount])
    WHERE [Status] IN (N'Queued', N'Sending') AND [IsDeleted] = 0;
GO

-- Retry job: failed notifications within max retry limit
CREATE NONCLUSTERED INDEX [IX_Notification_Status_RetryCount]
    ON [dbo].[Notification] ([Status], [RetryCount])
    INCLUDE ([NotificationId], [ScheduledAt], [MaxRetries])
    WHERE [Status] = N'Failed' AND [IsDeleted] = 0;
GO

-- All notifications for a user (inbox / history view)
CREATE NONCLUSTERED INDEX [IX_Notification_RecipientUserId_CreatedDate]
    ON [dbo].[Notification] ([RecipientUserId], [CreatedDate] DESC)
    INCLUDE ([NotificationId], [Status], [NotificationChannelId], [Subject])
    WHERE [IsDeleted] = 0;
GO

-- Notifications linked to a specific entity (e.g., all notifications for Appointment X)
CREATE NONCLUSTERED INDEX [IX_Notification_RelatedEntityType_RelatedEntityId]
    ON [dbo].[Notification] ([RelatedEntityType], [RelatedEntityId])
    WHERE [RelatedEntityId] IS NOT NULL AND [IsDeleted] = 0;
GO

-- Expired notifications cleanup job
CREATE NONCLUSTERED INDEX [IX_Notification_ExpiresAt_Status]
    ON [dbo].[Notification] ([ExpiresAt], [Status])
    WHERE [ExpiresAt] IS NOT NULL AND [Status] IN (N'Queued', N'Sending', N'Sent', N'Failed') AND [IsDeleted] = 0;
GO

-- Channel-filtered dispatch (per-channel worker threads)
CREATE NONCLUSTERED INDEX [IX_Notification_ChannelId_Status_ScheduledAt]
    ON [dbo].[Notification] ([NotificationChannelId], [Status], [ScheduledAt])
    WHERE [Status] = N'Queued' AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- NotificationDeliveryLog table indexes
-- --------------------------------------------------------

-- Delivery history per notification
CREATE NONCLUSTERED INDEX [IX_NotifDeliveryLog_NotificationId_AttemptNumber]
    ON [dbo].[NotificationDeliveryLog] ([NotificationId], [AttemptNumber])
    WHERE [IsDeleted] = 0;
GO

-- Failed delivery reporting
CREATE NONCLUSTERED INDEX [IX_NotifDeliveryLog_Outcome_AttemptedAt]
    ON [dbo].[NotificationDeliveryLog] ([Outcome], [AttemptedAt])
    WHERE [Outcome] IN (N'Failed', N'Bounced') AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- UserNotificationPreference table indexes
-- --------------------------------------------------------

-- Preference lookup before sending (every notification dispatch checks this)
CREATE NONCLUSTERED INDEX [IX_UserNotifPref_UserId]
    ON [dbo].[UserNotificationPreference] ([UserId])
    INCLUDE ([NotificationChannelId], [NotificationEventTypeId], [IsEnabled])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- NotificationOptOut table indexes
-- --------------------------------------------------------

-- Opt-out check (fast compliance gate — called before every send)
CREATE NONCLUSTERED INDEX [IX_NotificationOptOut_UserId_IsActive]
    ON [dbo].[NotificationOptOut] ([UserId], [IsActive])
    INCLUDE ([NotificationChannelId])
    WHERE [IsActive] = 1 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- InAppNotification table indexes
-- --------------------------------------------------------

-- Unread in-app notifications per user (bell-icon badge count)
CREATE NONCLUSTERED INDEX [IX_InAppNotification_RecipientUserId_IsRead]
    ON [dbo].[InAppNotification] ([RecipientUserId], [IsRead])
    INCLUDE ([InAppNotificationId], [Title], [CreatedDate], [ActionUrl])
    WHERE [IsDeleted] = 0;
GO

-- All in-app notifications for a user (notification center list)
CREATE NONCLUSTERED INDEX [IX_InAppNotification_RecipientUserId_CreatedDate]
    ON [dbo].[InAppNotification] ([RecipientUserId], [CreatedDate] DESC)
    WHERE [IsDeleted] = 0;
GO

-- Expired in-app notifications cleanup
CREATE NONCLUSTERED INDEX [IX_InAppNotification_ExpiresAt]
    ON [dbo].[InAppNotification] ([ExpiresAt])
    WHERE [ExpiresAt] IS NOT NULL AND [IsRead] = 0 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- NotificationTemplate indexes
-- --------------------------------------------------------

-- Template resolution (event type + channel + language = unique template)
CREATE NONCLUSTERED INDEX [IX_NotificationTemplate_EventType_Channel]
    ON [dbo].[NotificationTemplate] ([NotificationEventTypeId], [NotificationChannelId])
    INCLUDE ([NotificationTemplateId], [LanguageCode], [IsActive])
    WHERE [IsActive] = 1 AND [IsDeleted] = 0;
GO

PRINT 'NotificationDB indexes created successfully.';
GO
