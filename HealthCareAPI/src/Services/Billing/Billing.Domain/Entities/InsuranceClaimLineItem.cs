using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class InsuranceClaimLineItem : BaseEntity
{
    public Guid InsuranceClaimLineItemId { get; set; }
    public Guid InsuranceClaimId { get; set; }
    public Guid InvoiceLineItemId { get; set; }
    public decimal BilledAmount { get; set; }
    public decimal? AllowedAmount { get; set; }
    public decimal? PaidAmount { get; set; }
    public decimal? AdjustmentAmount { get; set; }
    public string? DenialCode { get; set; }
    public string? DenialReason { get; set; }
    public string Status { get; set; } = string.Empty;

    // Navigation properties
    public InsuranceClaim InsuranceClaim { get; set; } = null!;
    public InvoiceLineItem InvoiceLineItem { get; set; } = null!;
}
