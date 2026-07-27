using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class AllergyType : BaseEntity
{
    public Guid AllergyTypeId { get; set; }
    public string TypeCode { get; set; } = string.Empty;
    public string TypeName { get; set; } = string.Empty;
    public string? Description { get; set; }
}
