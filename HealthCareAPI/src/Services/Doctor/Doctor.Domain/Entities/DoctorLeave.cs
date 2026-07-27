using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class DoctorLeave : BaseEntity
{
    public Guid DoctorLeaveId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid LeaveTypeId { get; set; }
    public DateOnly StartDate { get; set; }
    public DateOnly EndDate { get; set; }
    public string? Reason { get; set; }
    public string Status { get; set; } = string.Empty;
    public string? ApprovedBy { get; set; }
    public DateTime? ApprovedDate { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
    public LeaveType LeaveType { get; set; } = null!;
}
