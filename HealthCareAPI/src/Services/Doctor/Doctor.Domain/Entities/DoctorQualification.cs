using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class DoctorQualification : BaseEntity
{
    public Guid DoctorQualificationId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid QualificationTypeId { get; set; }
    public string QualificationName { get; set; } = string.Empty;
    public string IssuingInstitution { get; set; } = string.Empty;
    public string? IssuingCountry { get; set; }
    public DateOnly AwardedDate { get; set; }
    public DateOnly? ExpiryDate { get; set; }
    public string? CertificateNumber { get; set; }
    public string? DocumentUrl { get; set; }
    public bool IsVerified { get; set; }
    public DateTime? VerifiedDate { get; set; }
    public string? VerifiedBy { get; set; }

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
    public QualificationType QualificationType { get; set; } = null!;
}
