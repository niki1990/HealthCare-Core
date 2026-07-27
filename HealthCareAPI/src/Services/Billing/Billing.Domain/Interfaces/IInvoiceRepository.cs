using HealthCare.Billing.Domain.Entities;

namespace HealthCare.Billing.Domain.Interfaces;

public interface IInvoiceRepository
{
    Task<Invoice?> GetByIdAsync(Guid invoiceId, CancellationToken ct = default);
    Task<IReadOnlyList<Invoice>> GetAllAsync(CancellationToken ct = default);
    Task<Invoice> AddAsync(Invoice invoice, CancellationToken ct = default);
    Task UpdateAsync(Invoice invoice, CancellationToken ct = default);
    Task<bool> ExistsByInvoiceNumberAsync(string invoiceNumber, CancellationToken ct = default);
}
