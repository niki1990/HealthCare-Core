using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore.Storage;

namespace HealthCare.Patient.Infrastructure.Persistence;

public sealed class PatientUnitOfWork : IUnitOfWork
{
    private readonly PatientDbContext _context;
    private IDbContextTransaction? _transaction;

    public PatientUnitOfWork(PatientDbContext context) => _context = context;

    public Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
        => _context.SaveChangesAsync(cancellationToken);

    public async Task BeginTransactionAsync(CancellationToken cancellationToken = default)
        => _transaction = await _context.Database.BeginTransactionAsync(cancellationToken);

    public async Task CommitAsync(CancellationToken cancellationToken = default)
    {
        if (_transaction is not null) { await _transaction.CommitAsync(cancellationToken); await _transaction.DisposeAsync(); _transaction = null; }
    }

    public async Task RollbackAsync(CancellationToken cancellationToken = default)
    {
        if (_transaction is not null) { await _transaction.RollbackAsync(cancellationToken); await _transaction.DisposeAsync(); _transaction = null; }
    }

    public void Dispose() { _transaction?.Dispose(); _context.Dispose(); }
}
