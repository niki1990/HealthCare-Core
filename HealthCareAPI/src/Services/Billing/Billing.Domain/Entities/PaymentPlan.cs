using HealthCare.SharedKernel.Domain;

namespace HealthCare.Billing.Domain.Entities;

public class PaymentPlan : BaseEntity
{
    public Guid PaymentPlanId { get; set; }
    public string PlanNumber { get; set; } = string.Empty;
    public Guid PatientId { get; set; }
    public Guid InvoiceId { get; set; }
    public decimal TotalAmount { get; set; }
    public int InstallmentCount { get; set; }
    public decimal InstallmentAmount { get; set; }
    public decimal InterestRate { get; set; }
    public DateOnly StartDate { get; set; }
    public DateOnly EndDate { get; set; }
    public string Status { get; set; } = string.Empty;
    public int PaidInstallments { get; set; }
    public decimal PaidAmount { get; set; }
    public string? Notes { get; set; }

    // Navigation properties
    public Invoice Invoice { get; set; } = null!;
}
