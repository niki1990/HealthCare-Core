using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class RecurrencePattern : BaseEntity
{
    public Guid RecurrencePatternId { get; set; }
    public string PatternCode { get; set; } = string.Empty;
    public string PatternName { get; set; } = string.Empty;
    public int IntervalDays { get; set; }
    public string? Description { get; set; }
}
