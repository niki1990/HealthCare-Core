using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class AvailabilitySlot : BaseEntity
{
    public Guid AvailabilitySlotId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid WorkScheduleId { get; set; }
    public DateOnly SlotDate { get; set; }
    public TimeOnly StartTime { get; set; }
    public TimeOnly EndTime { get; set; }
    public int MaxCapacity { get; set; }
    public int BookedCount { get; set; }
    public string SlotStatus { get; set; } = string.Empty;

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
    public WorkSchedule WorkSchedule { get; set; } = null!;
}
