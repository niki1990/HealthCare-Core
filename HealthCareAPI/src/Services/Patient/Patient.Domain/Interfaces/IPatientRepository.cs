using HealthCare.Patient.Domain.Entities;
using HealthCare.SharedKernel.Application;

namespace HealthCare.Patient.Domain.Interfaces;

public interface IPatientRepository
{
    Task<Entities.Patient?> GetByIdAsync(Guid patientId, CancellationToken ct = default);
    Task<Entities.Patient?> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<Entities.Patient?> GetByPatientNumberAsync(string patientNumber, CancellationToken ct = default);
    Task<PagedResult<Entities.Patient>> GetPagedAsync(int pageNumber, int pageSize, string? searchTerm = null, CancellationToken ct = default);
    Task<Entities.Patient> AddAsync(Entities.Patient patient, CancellationToken ct = default);
    Task UpdateAsync(Entities.Patient patient, CancellationToken ct = default);
    Task<bool> ExistsByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<string> GeneratePatientNumberAsync(CancellationToken ct = default);
}
