using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentStatus : BaseEntity
{
    public Guid AppointmentStatusId { get; set; }
    public string StatusCode { get; set; } = string.Empty;
    public string StatusName { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsFinalState { get; set; }
    public int SortOrder { get; set; }
}
