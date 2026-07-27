using HealthCare.SharedKernel.Domain;

namespace HealthCare.Notification.Domain.Entities;

public class NotificationDeliveryLog : BaseEntity
{
    public Guid NotificationDeliveryLogId { get; set; }
    public Guid NotificationId { get; set; }
    public int AttemptNumber { get; set; }
    public DateTime AttemptedAt { get; set; }
    public DateTime? DeliveredAt { get; set; }
    public string Outcome { get; set; } = string.Empty;
    public string? GatewayMessageId { get; set; }
    public string? GatewayResponse { get; set; }
    public string? ErrorCode { get; set; }
    public string? ErrorMessage { get; set; }

    // Navigation property
    public Entities.Notification Notification { get; set; } = null!;
}
