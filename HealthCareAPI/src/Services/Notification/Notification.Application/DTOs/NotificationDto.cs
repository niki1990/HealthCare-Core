namespace HealthCare.Notification.Application.DTOs;

public record NotificationDto(
    Guid NotificationId,
    string NotificationNumber,
    Guid RecipientUserId,
    string? RecipientEmail,
    string? RecipientPhone,
    string? Subject,
    string Body,
    string? RelatedEntityType,
    Guid? RelatedEntityId,
    DateTime ScheduledAt,
    DateTime? SentAt,
    DateTime? ExpiresAt,
    byte Priority,
    string Status,
    int RetryCount,
    int MaxRetries,
    string? LastError,
    DateTime CreatedDate);

public record InAppNotificationDto(
    Guid InAppNotificationId,
    Guid NotificationId,
    string Title,
    string Message,
    string? ActionUrl,
    string? IconType,
    bool IsRead,
    DateTime? ReadAt,
    DateTime? ExpiresAt,
    DateTime CreatedDate);

public record SendNotificationDto(
    Guid NotificationId,
    string NotificationNumber,
    string Status);
