using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class EmergencyContact : BaseEntity
{
    public Guid EmergencyContactId { get; set; }
    public Guid PatientId { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Relationship { get; set; } = string.Empty;
    public string PrimaryPhone { get; set; } = string.Empty;
    public string? SecondaryPhone { get; set; }
    public string? Email { get; set; }
    public string? Address { get; set; }
    public bool IsPrimary { get; set; }
    public int Priority { get; set; }

    public Patient Patient { get; set; } = null!;
}
