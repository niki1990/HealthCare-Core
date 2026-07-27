using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class QualificationType : BaseEntity
{
    public Guid QualificationTypeId { get; set; }
    public string TypeCode { get; set; } = string.Empty;
    public string TypeName { get; set; } = string.Empty;
    public string? Description { get; set; }

    // Navigation properties
    public ICollection<DoctorQualification> DoctorQualifications { get; set; } = [];
}
