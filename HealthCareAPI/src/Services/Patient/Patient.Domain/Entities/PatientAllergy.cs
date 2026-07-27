using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class PatientAllergy : BaseEntity
{
    public Guid PatientAllergyId { get; set; }
    public Guid PatientId { get; set; }
    public Guid AllergyTypeId { get; set; }
    public Guid AllergySeverityId { get; set; }
    public string AllergenName { get; set; } = string.Empty;
    public string? ReactionDescription { get; set; }
    public DateOnly? OnsetDate { get; set; }
    public bool IsActive { get; set; } = true;
    public string? VerifiedBy { get; set; }
    public DateTime? VerifiedDate { get; set; }
    public string? Notes { get; set; }

    public Patient Patient { get; set; } = null!;
    public AllergyType AllergyType { get; set; } = null!;
    public AllergySeverity AllergySeverity { get; set; } = null!;
}
