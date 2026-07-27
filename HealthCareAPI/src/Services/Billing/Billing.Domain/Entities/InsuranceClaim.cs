using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class InsuranceClaim : BaseEntity
{
    public Guid InsuranceClaimId { get; set; }
    public string ClaimNumber { get; set; } = string.Empty;
    public Guid PatientId { get; set; }
    public Guid? PatientInsuranceId { get; set; }
    public string InsuranceProviderCode { get; set; } = string.Empty;
    public string PolicyNumber { get; set; } = string.Empty;
    public Guid AppointmentId { get; set; }
    public DateOnly ClaimDate { get; set; }
    public decimal TotalBilledAmount { get; set; }
    public decimal? AllowedAmount { get; set; }
    public decimal? CopayAmount { get; set; }
    public decimal? DeductibleAmount { get; set; }
    public decimal? CoInsuranceAmount { get; set; }
    public decimal? InsurancePaidAmount { get; set; }
    public decimal? PatientResponsibility { get; set; }
    public string Status { get; set; } = string.Empty;
    public DateTime? SubmittedAt { get; set; }
    public DateTime? AdjudicatedAt { get; set; }
    public string? DenialReason { get; set; }
    public string? AuthorizationNumber { get; set; }
    public string? Notes { get; set; }
    public Guid? InvoiceId { get; set; }

    // Navigation properties
    public Invoice? Invoice { get; set; }
    public ICollection<InsuranceClaimLineItem> LineItems { get; set; } = [];
}
