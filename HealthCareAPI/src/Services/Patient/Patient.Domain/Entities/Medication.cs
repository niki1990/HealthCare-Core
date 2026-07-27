using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class Medication : BaseEntity
{
    public Guid MedicationId { get; set; }
    public string MedicationName { get; set; } = string.Empty;
    public string? GenericName { get; set; }
    public string? NdcCode { get; set; }
    public string? DrugClass { get; set; }
    public bool IsActive { get; set; } = true;
}
