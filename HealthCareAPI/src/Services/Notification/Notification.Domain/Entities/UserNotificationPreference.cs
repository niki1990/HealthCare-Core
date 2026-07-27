using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class UserNotificationPreference : BaseEntity
{
    public Guid UserNotificationPreferenceId { get; set; }
    public Guid UserId { get; set; }
    public Guid NotificationChannelId { get; set; }
    public Guid NotificationEventTypeId { get; set; }
    public bool IsEnabled { get; set; }
    public TimeOnly? QuietHoursStart { get; set; }
    public TimeOnly? QuietHoursEnd { get; set; }

    // Navigation properties
    public NotificationChannel NotificationChannel { get; set; } = null!;
    public NotificationEventType NotificationEventType { get; set; } = null!;
}
