using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class Department : BaseEntity
{
    public Guid DepartmentId { get; set; }
    public string DepartmentCode { get; set; } = string.Empty;
    public string DepartmentName { get; set; } = string.Empty;
    public string? Location { get; set; }
    public string? ContactPhone { get; set; }
    public string? ContactEmail { get; set; }
    public Guid? HeadDoctorId { get; set; }
    public bool IsActive { get; set; } = true;

    // Navigation properties
    public ICollection<Doctor> Doctors { get; set; } = [];
}
