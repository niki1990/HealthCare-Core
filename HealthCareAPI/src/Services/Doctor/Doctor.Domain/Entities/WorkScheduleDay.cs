using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class WorkScheduleDay : BaseEntity
{
    public Guid WorkScheduleDayId { get; set; }
    public Guid WorkScheduleId { get; set; }
    public byte DayOfWeek { get; set; }
    public TimeOnly StartTime { get; set; }
    public TimeOnly EndTime { get; set; }
    public int SlotDurationMinutes { get; set; }
    public int MaxAppointmentsPerSlot { get; set; }
    public bool IsActive { get; set; } = true;

    // Navigation properties
    public WorkSchedule WorkSchedule { get; set; } = null!;
}
