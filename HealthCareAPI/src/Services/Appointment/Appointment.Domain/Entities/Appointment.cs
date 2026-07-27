using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class Appointment : AuditableEntity
{
    public Guid AppointmentId { get; set; }
    public string AppointmentNumber { get; set; } = string.Empty;
    public Guid PatientId { get; set; }
    public Guid DoctorId { get; set; }
    public Guid? AvailabilitySlotId { get; set; }
    public Guid AppointmentTypeId { get; set; }
    public Guid AppointmentStatusId { get; set; }
    public DateOnly AppointmentDate { get; set; }
    public TimeOnly StartTime { get; set; }
    public TimeOnly EndTime { get; set; }
    public int DurationMinutes { get; set; }
    public string? ChiefComplaint { get; set; }
    public Guid? SpecialtyId { get; set; }
    public string? RoomNumber { get; set; }
    public bool IsTelemedicine { get; set; }
    public string? TelemedicineUrl { get; set; }
    public bool IsRecurring { get; set; }
    public Guid? RecurrencePatternId { get; set; }
    public Guid? ParentAppointmentId { get; set; }
    public DateOnly? RecurrenceEndDate { get; set; }
    public string BookedBy { get; set; } = string.Empty;
    public DateTime BookedAt { get; set; }
    public DateTime? ConfirmedAt { get; set; }
    public DateTime? ReminderSentAt { get; set; }
    public string? PatientNotes { get; set; }
    public string? InternalNotes { get; set; }

    // Navigation properties
    public AppointmentType AppointmentType { get; set; } = null!;
    public AppointmentStatus AppointmentStatus { get; set; } = null!;
    public RecurrencePattern? RecurrencePattern { get; set; }
    public Appointment? ParentAppointment { get; set; }
    public ICollection<AppointmentStatusHistory> StatusHistories { get; set; } = [];
    public ICollection<AppointmentCancellation> Cancellations { get; set; } = [];
    public ICollection<AppointmentCheckIn> CheckIns { get; set; } = [];
    public ICollection<AppointmentReschedule> Reschedules { get; set; } = [];
    public ICollection<AppointmentDocument> Documents { get; set; } = [];
    public ICollection<ClinicalNote> ClinicalNotes { get; set; } = [];
    public ICollection<Prescription> Prescriptions { get; set; } = [];
}
