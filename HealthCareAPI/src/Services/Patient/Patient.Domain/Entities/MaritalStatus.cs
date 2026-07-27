using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class MaritalStatus : BaseEntity
{
    public Guid MaritalStatusId { get; set; }
    public string StatusCode { get; set; } = string.Empty;
    public string StatusName { get; set; } = string.Empty;
}
