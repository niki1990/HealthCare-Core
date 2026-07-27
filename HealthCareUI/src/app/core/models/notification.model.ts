export interface NotificationDto {
  notificationId: string;
  notificationNumber: string;
  recipientUserId: string;
  recipientEmail?: string;
  recipientPhone?: string;
  subject?: string;
  body: string;
  relatedEntityType?: string;
  relatedEntityId?: string;
  scheduledAt: string;
  sentAt?: string;
  expiresAt?: string;
  priority: number;
  status: string;
  retryCount: number;
  maxRetries: number;
  lastError?: string;
  createdDate: string;
}

export interface InAppNotificationDto {
  inAppNotificationId: string;
  notificationId: string;
  title: string;
  message: string;
  actionUrl?: string;
  iconType?: string;
  isRead: boolean;
  readAt?: string;
  expiresAt?: string;
  createdDate: string;
}

export interface SendNotificationRequest {
  recipientUserId: string;
  recipientEmail?: string;
  recipientPhone?: string;
  recipientDeviceToken?: string;
  notificationEventTypeId: string;
  notificationChannelId: string;
  notificationTemplateId?: string;
  subject?: string;
  body: string;
  relatedEntityType?: string;
  relatedEntityId?: string;
  priority: number;
  maxRetries: number;
}

export interface SendNotificationResponse {
  notificationId: string;
  notificationNumber: string;
  status: string;
}
