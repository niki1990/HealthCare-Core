using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentReschedule : BaseEntity
{
    public Guid AppointmentRescheduleId { get; set; }
    public Guid AppointmentId { get; set; }
    public DateOnly OriginalDate { get; set; }
    public TimeOnly OriginalStartTime { get; set; }
    public DateOnly NewDate { get; set; }
    public TimeOnly NewStartTime { get; set; }
    public string RescheduledBy { get; set; } = string.Empty;
    public string RescheduledByRole { get; set; } = string.Empty;
    public string? Reason { get; set; }
    public DateTime RescheduledAt { get; set; }

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
}
