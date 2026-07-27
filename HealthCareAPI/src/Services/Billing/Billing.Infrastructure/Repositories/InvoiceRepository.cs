using HealthCare.Billing.Domain.Entities;
using HealthCare.Billing.Domain.Interfaces;
using HealthCare.Billing.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Billing.Infrastructure.Repositories;

public sealed class InvoiceRepository : IInvoiceRepository
{
    private readonly BillingDbContext _context;

    public InvoiceRepository(BillingDbContext context)
    {
        _context = context;
    }

    public async Task<Invoice?> GetByIdAsync(Guid invoiceId, CancellationToken ct = default)
    {
        return await _context.Invoices
            .Include(i => i.LineItems)
            .FirstOrDefaultAsync(i => i.InvoiceId == invoiceId, ct);
    }

    public async Task<IReadOnlyList<Invoice>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Invoices
            .AsNoTracking()
            .OrderByDescending(i => i.InvoiceDate)
            .ToListAsync(ct);
    }

    public async Task<Invoice> AddAsync(Invoice invoice, CancellationToken ct = default)
    {
        await _context.Invoices.AddAsync(invoice, ct);
        return invoice;
    }

    public Task UpdateAsync(Invoice invoice, CancellationToken ct = default)
    {
        _context.Invoices.Update(invoice);
        return Task.CompletedTask;
    }

    public async Task<bool> ExistsByInvoiceNumberAsync(string invoiceNumber, CancellationToken ct = default)
    {
        return await _context.Invoices.AnyAsync(i => i.InvoiceNumber == invoiceNumber, ct);
    }
}
