using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class NotificationOptOut : BaseEntity
{
    public Guid NotificationOptOutId { get; set; }
    public Guid UserId { get; set; }
    public Guid? NotificationChannelId { get; set; }
    public DateTime OptedOutAt { get; set; }
    public string? Reason { get; set; }
    public DateTime? OptedBackInAt { get; set; }
    public bool IsActive { get; set; }

    // Navigation property
    public NotificationChannel? NotificationChannel { get; set; }
}
