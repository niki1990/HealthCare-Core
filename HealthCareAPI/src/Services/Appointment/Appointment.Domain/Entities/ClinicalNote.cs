using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class ClinicalNote : BaseEntity
{
    public Guid ClinicalNoteId { get; set; }
    public Guid AppointmentId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid PatientId { get; set; }
    public DateTime NoteDate { get; set; }
    public string? Subjective { get; set; }
    public string? Objective { get; set; }
    public string? Assessment { get; set; }
    public string? Plan { get; set; }
    public bool FollowUpRequired { get; set; }
    public int? FollowUpInDays { get; set; }
    public bool IsSigned { get; set; }
    public DateTime? SignedAt { get; set; }
    public string? SignedBy { get; set; }
    public bool IsAddendum { get; set; }
    public Guid? ParentNoteId { get; set; }

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
    public ClinicalNote? ParentNote { get; set; }
    public ICollection<Prescription> Prescriptions { get; set; } = [];
}
