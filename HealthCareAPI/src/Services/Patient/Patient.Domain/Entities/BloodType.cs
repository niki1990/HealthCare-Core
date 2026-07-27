using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class BloodType : BaseEntity
{
    public Guid BloodTypeId { get; set; }
    public string BloodTypeCode { get; set; } = string.Empty;
    public string BloodTypeName { get; set; } = string.Empty;
}
