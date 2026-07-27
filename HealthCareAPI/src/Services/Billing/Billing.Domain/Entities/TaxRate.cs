using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class TaxRate : BaseEntity
{
    public Guid TaxRateId { get; set; }
    public string TaxCode { get; set; } = string.Empty;
    public string TaxName { get; set; } = string.Empty;
    public decimal Rate { get; set; }
    public string? Jurisdiction { get; set; }
    public bool IsActive { get; set; }
    public DateOnly EffectiveFrom { get; set; }
    public DateOnly? EffectiveTo { get; set; }

    // Navigation properties
    public ICollection<InvoiceLineItem> InvoiceLineItems { get; set; } = [];
}
