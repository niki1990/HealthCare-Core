using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentCancellation : BaseEntity
{
    public Guid AppointmentCancellationId { get; set; }
    public Guid AppointmentId { get; set; }
    public Guid CancellationReasonId { get; set; }
    public DateTime CancelledAt { get; set; }
    public string CancelledBy { get; set; } = string.Empty;
    public string CancelledByRole { get; set; } = string.Empty;
    public decimal? HoursBeforeAppointment { get; set; }
    public bool LateCancelFeeApplied { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
    public CancellationReason CancellationReason { get; set; } = null!;
}
