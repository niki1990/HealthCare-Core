using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class NotificationTemplate : BaseEntity
{
    public Guid NotificationTemplateId { get; set; }
    public Guid NotificationEventTypeId { get; set; }
    public Guid NotificationChannelId { get; set; }
    public string LanguageCode { get; set; } = string.Empty;
    public string TemplateName { get; set; } = string.Empty;
    public string? SubjectTemplate { get; set; }
    public string BodyTemplate { get; set; } = string.Empty;
    public string? PushTitleTemplate { get; set; }
    public bool IsActive { get; set; }
    public int Version { get; set; }

    // Navigation properties
    public NotificationEventType NotificationEventType { get; set; } = null!;
    public NotificationChannel NotificationChannel { get; set; } = null!;
    public ICollection<Notification> Notifications { get; set; } = [];
}
