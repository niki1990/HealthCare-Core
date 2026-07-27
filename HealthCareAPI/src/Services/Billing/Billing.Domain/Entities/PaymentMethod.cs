using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class PaymentMethod : BaseEntity
{
    public Guid PaymentMethodId { get; set; }
    public string MethodCode { get; set; } = string.Empty;
    public string MethodName { get; set; } = string.Empty;
    public bool IsElectronic { get; set; }
    public bool IsActive { get; set; }

    // Navigation properties
    public ICollection<Payment> Payments { get; set; } = [];
}
