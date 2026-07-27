using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class Notification : AuditableEntity
{
    public Guid NotificationId { get; set; }
    public string NotificationNumber { get; set; } = string.Empty;
    public Guid RecipientUserId { get; set; }
    public string? RecipientEmail { get; set; }
    public string? RecipientPhone { get; set; }
    public string? RecipientDeviceToken { get; set; }
    public Guid NotificationEventTypeId { get; set; }
    public Guid NotificationChannelId { get; set; }
    public Guid? NotificationTemplateId { get; set; }
    public string? Subject { get; set; }
    public string Body { get; set; } = string.Empty;
    public string? RelatedEntityType { get; set; }
    public Guid? RelatedEntityId { get; set; }
    public DateTime ScheduledAt { get; set; }
    public DateTime? SentAt { get; set; }
    public DateTime? ExpiresAt { get; set; }
    public byte Priority { get; set; }
    public string Status { get; set; } = string.Empty;
    public int RetryCount { get; set; }
    public int MaxRetries { get; set; }
    public string? LastError { get; set; }

    // Navigation properties
    public NotificationEventType NotificationEventType { get; set; } = null!;
    public NotificationChannel NotificationChannel { get; set; } = null!;
    public NotificationTemplate? NotificationTemplate { get; set; }
    public ICollection<NotificationDeliveryLog> DeliveryLogs { get; set; } = [];
    public ICollection<InAppNotification> InAppNotifications { get; set; } = [];
}
