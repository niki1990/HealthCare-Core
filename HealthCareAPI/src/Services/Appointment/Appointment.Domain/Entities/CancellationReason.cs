using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class CancellationReason : BaseEntity
{
    public Guid CancellationReasonId { get; set; }
    public string ReasonCode { get; set; } = string.Empty;
    public string ReasonName { get; set; } = string.Empty;
    public string CancelledBy { get; set; } = string.Empty;
}
