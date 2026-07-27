using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class Doctor : AuditableEntity
{
    public Guid DoctorId { get; set; }
    public Guid UserId { get; set; }
    public string DoctorNumber { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string? MiddleName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public string? Title { get; set; }
    public string? Suffix { get; set; }
    public Guid DepartmentId { get; set; }
    public Guid PrimarySpecialtyId { get; set; }
    public string LicenseNumber { get; set; } = string.Empty;
    public string? LicenseState { get; set; }
    public DateOnly LicenseExpiryDate { get; set; }
    public string? NpiNumber { get; set; }
    public string? DeaNumber { get; set; }
    public DateOnly? DateOfBirth { get; set; }
    public string? GenderCode { get; set; }
    public string PrimaryPhone { get; set; } = string.Empty;
    public string? SecondaryPhone { get; set; }
    public string Email { get; set; } = string.Empty;
    public string? Biography { get; set; }
    public string? ProfilePhotoUrl { get; set; }
    public int? YearsOfExperience { get; set; }
    public decimal ConsultationFee { get; set; }
    public decimal FollowUpFee { get; set; }
    public bool IsActive { get; set; } = true;
    public bool IsAcceptingPatients { get; set; } = true;
    public DateOnly JoinDate { get; set; }

    // Navigation properties
    public Department Department { get; set; } = null!;
    public Specialty PrimarySpecialty { get; set; } = null!;
    public ICollection<DoctorSpecialty> DoctorSpecialties { get; set; } = [];
    public ICollection<DoctorQualification> DoctorQualifications { get; set; } = [];
    public ICollection<WorkSchedule> WorkSchedules { get; set; } = [];
    public ICollection<AvailabilitySlot> AvailabilitySlots { get; set; } = [];
    public ICollection<DoctorLeave> DoctorLeaves { get; set; } = [];
    public ICollection<DoctorRating> DoctorRatings { get; set; } = [];

    public string FullName => string.IsNullOrWhiteSpace(MiddleName)
        ? $"{FirstName} {LastName}"
        : $"{FirstName} {MiddleName} {LastName}";
}
