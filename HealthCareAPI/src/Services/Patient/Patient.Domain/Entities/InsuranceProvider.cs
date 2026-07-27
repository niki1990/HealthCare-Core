using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class InsuranceProvider : BaseEntity
{
    public Guid InsuranceProviderId { get; set; }
    public string ProviderName { get; set; } = string.Empty;
    public string ProviderCode { get; set; } = string.Empty;
    public string? ContactPhone { get; set; }
    public string? ContactEmail { get; set; }
    public string? Website { get; set; }
    public string? Address { get; set; }
    public bool IsActive { get; set; } = true;
}
