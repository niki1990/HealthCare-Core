using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class PatientMedication : BaseEntity
{
    public Guid PatientMedicationId { get; set; }
    public Guid PatientId { get; set; }
    public Guid MedicationId { get; set; }
    public string Dosage { get; set; } = string.Empty;
    public string Frequency { get; set; } = string.Empty;
    public string? Route { get; set; }
    public DateOnly StartDate { get; set; }
    public DateOnly? EndDate { get; set; }
    public string? PrescribedBy { get; set; }
    public bool IsCurrentlyTaking { get; set; } = true;
    public string? Notes { get; set; }

    public Patient Patient { get; set; } = null!;
    public Medication Medication { get; set; } = null!;
}
