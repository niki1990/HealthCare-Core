using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class WorkSchedule : BaseEntity
{
    public Guid WorkScheduleId { get; set; }
    public Guid DoctorId { get; set; }
    public string ScheduleName { get; set; } = string.Empty;
    public DateOnly EffectiveFrom { get; set; }
    public DateOnly? EffectiveTo { get; set; }
    public bool IsActive { get; set; } = true;
    public string? Notes { get; set; }

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
    public ICollection<WorkScheduleDay> WorkScheduleDays { get; set; } = [];
    public ICollection<AvailabilitySlot> AvailabilitySlots { get; set; } = [];
}
