using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class Payment : BaseEntity
{
    public Guid PaymentId { get; set; }
    public string PaymentNumber { get; set; } = string.Empty;
    public Guid InvoiceId { get; set; }
    public Guid PatientId { get; set; }
    public Guid PaymentMethodId { get; set; }
    public DateTime PaymentDate { get; set; }
    public decimal Amount { get; set; }
    public string CurrencyCode { get; set; } = string.Empty;
    public string? TransactionReference { get; set; }
    public string PayerType { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? GatewayResponse { get; set; }
    public DateTime? ProcessedAt { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Invoice Invoice { get; set; } = null!;
    public PaymentMethod PaymentMethod { get; set; } = null!;
    public ICollection<Refund> Refunds { get; set; } = [];
}
