using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class Prescription : BaseEntity
{
    public Guid PrescriptionId { get; set; }
    public Guid AppointmentId { get; set; }
    public Guid? ClinicalNoteId { get; set; }
    public Guid PatientId { get; set; }
    public Guid DoctorId { get; set; }
    public DateTime PrescriptionDate { get; set; }
    public string MedicationName { get; set; } = string.Empty;
    public string? GenericName { get; set; }
    public string? NdcCode { get; set; }
    public string Dosage { get; set; } = string.Empty;
    public string Frequency { get; set; } = string.Empty;
    public string? Route { get; set; }
    public int? DurationDays { get; set; }
    public decimal? Quantity { get; set; }
    public int Refills { get; set; }
    public string? Instructions { get; set; }
    public bool IsControlledSubstance { get; set; }
    public string Status { get; set; } = string.Empty;

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
    public ClinicalNote? ClinicalNote { get; set; }
}
