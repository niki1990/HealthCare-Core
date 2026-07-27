using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class DoctorSpecialty : BaseEntity
{
    public Guid DoctorSpecialtyId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid SpecialtyId { get; set; }
    public bool IsPrimary { get; set; }
    public DateOnly? CertifiedDate { get; set; }

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
    public Specialty Specialty { get; set; } = null!;
}
