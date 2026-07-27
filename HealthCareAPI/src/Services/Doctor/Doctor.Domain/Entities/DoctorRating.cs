using HealthCare.SharedKernel.Domain;

namespace HealthCare.Doctor.Domain.Entities;

public class DoctorRating : BaseEntity
{
    public Guid DoctorRatingId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid PatientId { get; set; }
    public Guid AppointmentId { get; set; }
    public byte Rating { get; set; }
    public string? ReviewTitle { get; set; }
    public string? ReviewText { get; set; }
    public bool IsAnonymous { get; set; }
    public bool IsVerified { get; set; }
    public bool IsPublished { get; set; }

    // Navigation properties
    public Doctor Doctor { get; set; } = null!;
}
