using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class NotificationChannel : BaseEntity
{
    public Guid NotificationChannelId { get; set; }
    public string ChannelCode { get; set; } = string.Empty;
    public string ChannelName { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; }

    // Navigation properties
    public ICollection<Notification> Notifications { get; set; } = [];
    public ICollection<NotificationTemplate> Templates { get; set; } = [];
    public ICollection<UserNotificationPreference> UserPreferences { get; set; } = [];
    public ICollection<NotificationOptOut> OptOuts { get; set; } = [];
}
