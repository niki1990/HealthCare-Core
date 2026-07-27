using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class InvoiceLineItem : BaseEntity
{
    public Guid InvoiceLineItemId { get; set; }
    public Guid InvoiceId { get; set; }
    public Guid ServiceCodeId { get; set; }
    public string Description { get; set; } = string.Empty;
    public decimal Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal DiscountPercent { get; set; }
    public decimal DiscountAmount { get; set; }
    public Guid? TaxRateId { get; set; }
    public decimal TaxAmount { get; set; }
    public decimal LineTotal { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Invoice Invoice { get; set; } = null!;
    public ServiceCode ServiceCode { get; set; } = null!;
    public TaxRate? TaxRate { get; set; }
    public ICollection<InsuranceClaimLineItem> InsuranceClaimLineItems { get; set; } = [];
}
