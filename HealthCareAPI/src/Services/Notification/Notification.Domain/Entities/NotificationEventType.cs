using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class NotificationEventType : BaseEntity
{
    public Guid NotificationEventTypeId { get; set; }
    public string EventCode { get; set; } = string.Empty;
    public string EventName { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? DefaultChannels { get; set; }
    public bool IsActive { get; set; }

    // Navigation properties
    public ICollection<Notification> Notifications { get; set; } = [];
    public ICollection<NotificationTemplate> Templates { get; set; } = [];
    public ICollection<UserNotificationPreference> UserPreferences { get; set; } = [];
}
