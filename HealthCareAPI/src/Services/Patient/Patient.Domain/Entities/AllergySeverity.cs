using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class AllergySeverity : BaseEntity
{
    public Guid AllergySeverityId { get; set; }
    public string SeverityCode { get; set; } = string.Empty;
    public string SeverityName { get; set; } = string.Empty;
    public int SeverityLevel { get; set; }
}
