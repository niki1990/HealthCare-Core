using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class MedicalHistory : BaseEntity
{
    public Guid MedicalHistoryId { get; set; }
    public Guid PatientId { get; set; }
    public string IcdCode { get; set; } = string.Empty;
    public string DiagnosisName { get; set; } = string.Empty;
    public DateOnly? DiagnosisDate { get; set; }
    public DateOnly? ResolvedDate { get; set; }
    public bool IsChronic { get; set; }
    public bool IsResolved { get; set; }
    public string? Notes { get; set; }
    public string? RecordedBy { get; set; }

    public Patient Patient { get; set; } = null!;
}
