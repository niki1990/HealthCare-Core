using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentCheckIn : BaseEntity
{
    public Guid AppointmentCheckInId { get; set; }
    public Guid AppointmentId { get; set; }
    public DateTime CheckedInAt { get; set; }
    public string CheckedInBy { get; set; } = string.Empty;
    public string ArrivalStatus { get; set; } = string.Empty;
    public int? MinutesLate { get; set; }
    public int? QueueNumber { get; set; }
    public string? TriageNotes { get; set; }
    public DateTime? SeenByDoctorAt { get; set; }
    public DateTime? CheckedOutAt { get; set; }

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
}
