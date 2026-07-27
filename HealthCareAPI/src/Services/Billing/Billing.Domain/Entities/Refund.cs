using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class Refund : BaseEntity
{
    public Guid RefundId { get; set; }
    public string RefundNumber { get; set; } = string.Empty;
    public Guid PaymentId { get; set; }
    public Guid InvoiceId { get; set; }
    public DateTime RefundDate { get; set; }
    public decimal Amount { get; set; }
    public string Reason { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DateTime? ProcessedAt { get; set; }
    public string? ProcessedBy { get; set; }
    public string? TransactionReference { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Payment Payment { get; set; } = null!;
    public Invoice Invoice { get; set; } = null!;
}
