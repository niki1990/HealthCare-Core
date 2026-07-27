using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class InAppNotification : BaseEntity
{
    public Guid InAppNotificationId { get; set; }
    public Guid NotificationId { get; set; }
    public Guid RecipientUserId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string? ActionUrl { get; set; }
    public string? IconType { get; set; }
    public bool IsRead { get; set; }
    public DateTime? ReadAt { get; set; }
    public DateTime? ExpiresAt { get; set; }

    // Navigation property
    public Entities.Notification Notification { get; set; } = null!;
}
