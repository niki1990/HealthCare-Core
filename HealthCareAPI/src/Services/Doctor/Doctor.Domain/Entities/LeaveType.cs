using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class LeaveType : BaseEntity
{
    public Guid LeaveTypeId { get; set; }
    public string TypeCode { get; set; } = string.Empty;
    public string TypeName { get; set; } = string.Empty;
    public bool IsPaid { get; set; }

    // Navigation properties
    public ICollection<DoctorLeave> DoctorLeaves { get; set; } = [];
}
