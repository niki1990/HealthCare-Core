using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class WaitingList : BaseEntity
{
    public Guid WaitingListId { get; set; }
    public Guid PatientId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid AppointmentTypeId { get; set; }
    public DateOnly RequestedDateFrom { get; set; }
    public DateOnly? RequestedDateTo { get; set; }
    public TimeOnly? PreferredTimeFrom { get; set; }
    public TimeOnly? PreferredTimeTo { get; set; }
    public int Priority { get; set; }
    public string Status { get; set; } = string.Empty;
    public Guid? OfferedAppointmentId { get; set; }
    public DateTime? OfferedAt { get; set; }
    public DateTime? ExpiresAt { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public AppointmentType AppointmentType { get; set; } = null!;
}
