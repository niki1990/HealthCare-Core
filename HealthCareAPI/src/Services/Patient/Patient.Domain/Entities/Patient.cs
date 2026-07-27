using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class Patient : AuditableEntity
{
    public Guid PatientId { get; set; }
    public Guid UserId { get; set; }
    public string PatientNumber { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string? MiddleName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public DateOnly DateOfBirth { get; set; }
    public Guid GenderId { get; set; }
    public Guid? MaritalStatusId { get; set; }
    public Guid? BloodTypeId { get; set; }
    public string? NationalId { get; set; }
    public string? PassportNumber { get; set; }
    public string? Nationality { get; set; }
    public string PrimaryPhone { get; set; } = string.Empty;
    public string? SecondaryPhone { get; set; }
    public string? Email { get; set; }
    public string? AddressLine1 { get; set; }
    public string? AddressLine2 { get; set; }
    public string? City { get; set; }
    public string? State { get; set; }
    public string? PostalCode { get; set; }
    public string? Country { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime RegistrationDate { get; set; }
    public string? ProfilePhotoUrl { get; set; }
    public string? Notes { get; set; }

    // Navigation
    public Gender Gender { get; set; } = null!;
    public MaritalStatus? MaritalStatus { get; set; }
    public BloodType? BloodType { get; set; }
    public ICollection<EmergencyContact> EmergencyContacts { get; set; } = [];
    public ICollection<MedicalHistory> MedicalHistories { get; set; } = [];
    public ICollection<PatientAllergy> Allergies { get; set; } = [];
    public ICollection<PatientMedication> Medications { get; set; } = [];
    public ICollection<VitalSign> VitalSigns { get; set; } = [];
    public ICollection<PatientDocument> Documents { get; set; } = [];
    public ICollection<PatientInsurance> Insurances { get; set; } = [];

    public string FullName => string.IsNullOrEmpty(MiddleName)
        ? $"{FirstName} {LastName}"
        : $"{FirstName} {MiddleName} {LastName}";

    public int Age => DateOnly.FromDateTime(DateTime.Today).Year - DateOfBirth.Year -
        (DateOnly.FromDateTime(DateTime.Today) < DateOfBirth.AddYears(DateOnly.FromDateTime(DateTime.Today).Year - DateOfBirth.Year) ? 1 : 0);
}
