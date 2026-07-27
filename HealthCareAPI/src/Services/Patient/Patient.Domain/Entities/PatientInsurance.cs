using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class PatientInsurance : BaseEntity
{
    public Guid PatientInsuranceId { get; set; }
    public Guid PatientId { get; set; }
    public Guid InsuranceProviderId { get; set; }
    public string PolicyNumber { get; set; } = string.Empty;
    public string? GroupNumber { get; set; }
    public string? PlanName { get; set; }
    public string PolicyHolderName { get; set; } = string.Empty;
    public DateOnly? PolicyHolderDOB { get; set; }
    public string Relationship { get; set; } = string.Empty;
    public DateOnly EffectiveDate { get; set; }
    public DateOnly? ExpiryDate { get; set; }
    public decimal? CopayAmount { get; set; }
    public decimal? DeductibleAmount { get; set; }
    public decimal? CoInsurancePercent { get; set; }
    public bool IsPrimary { get; set; }
    public bool IsActive { get; set; } = true;

    public Patient Patient { get; set; } = null!;
    public InsuranceProvider InsuranceProvider { get; set; } = null!;
}
