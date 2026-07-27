using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentStatusHistory : BaseEntity
{
    public Guid AppointmentStatusHistoryId { get; set; }
    public Guid AppointmentId { get; set; }
    public Guid? FromStatusId { get; set; }
    public Guid ToStatusId { get; set; }
    public DateTime ChangedAt { get; set; }
    public string ChangedBy { get; set; } = string.Empty;
    public string? Reason { get; set; }

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
    public AppointmentStatus? FromStatus { get; set; }
    public AppointmentStatus ToStatus { get; set; } = null!;
}
