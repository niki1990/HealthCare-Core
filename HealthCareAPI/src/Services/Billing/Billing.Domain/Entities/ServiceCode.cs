using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class ServiceCode : BaseEntity
{
    public Guid ServiceCodeId { get; set; }
    public string Code { get; set; } = string.Empty;
    public string CodeType { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string? Category { get; set; }
    public decimal UnitPrice { get; set; }
    public bool IsActive { get; set; }

    // Navigation properties
    public ICollection<InvoiceLineItem> InvoiceLineItems { get; set; } = [];
}
