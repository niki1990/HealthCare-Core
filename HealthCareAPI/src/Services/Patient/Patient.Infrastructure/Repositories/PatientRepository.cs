using HealthCare.Patient.Domain.Interfaces;
using HealthCare.Patient.Infrastructure.Persistence;
using HealthCare.SharedKernel.Application;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Patient.Infrastructure.Repositories;

public sealed class PatientRepository : IPatientRepository
{
    private readonly PatientDbContext _context;

    public PatientRepository(PatientDbContext context)
    {
        _context = context;
    }

    public async Task<Domain.Entities.Patient?> GetByIdAsync(Guid patientId, CancellationToken ct = default)
    {
        return await _context.Patients
            .Include(p => p.Gender)
            .Include(p => p.MaritalStatus)
            .Include(p => p.BloodType)
            .Include(p => p.EmergencyContacts.Where(ec => !ec.IsDeleted))
            .Include(p => p.Allergies.Where(a => !a.IsDeleted))
                .ThenInclude(a => a.AllergyType)
            .Include(p => p.Allergies.Where(a => !a.IsDeleted))
                .ThenInclude(a => a.AllergySeverity)
            .Include(p => p.Medications.Where(m => !m.IsDeleted))
                .ThenInclude(m => m.Medication)
            .FirstOrDefaultAsync(p => p.PatientId == patientId, ct);
    }

    public async Task<Domain.Entities.Patient?> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
    {
        return await _context.Patients
            .Include(p => p.Gender)
            .FirstOrDefaultAsync(p => p.UserId == userId, ct);
    }

    public async Task<Domain.Entities.Patient?> GetByPatientNumberAsync(string patientNumber, CancellationToken ct = default)
    {
        return await _context.Patients
            .FirstOrDefaultAsync(p => p.PatientNumber == patientNumber, ct);
    }

    public async Task<PagedResult<Domain.Entities.Patient>> GetPagedAsync(
        int pageNumber, int pageSize, string? searchTerm = null, CancellationToken ct = default)
    {
        var query = _context.Patients
            .Include(p => p.Gender)
            .Include(p => p.MaritalStatus)
            .Include(p => p.BloodType)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(searchTerm))
        {
            var term = searchTerm.ToLower();
            query = query.Where(p =>
                p.FirstName.ToLower().Contains(term) ||
                p.LastName.ToLower().Contains(term) ||
                p.PatientNumber.ToLower().Contains(term) ||
                (p.Email != null && p.Email.ToLower().Contains(term)));
        }

        var totalCount = await query.CountAsync(ct);
        var items = await query
            .OrderBy(p => p.LastName).ThenBy(p => p.FirstName)
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);

        return new PagedResult<Domain.Entities.Patient>(items, totalCount, pageNumber, pageSize);
    }

    public async Task<Domain.Entities.Patient> AddAsync(Domain.Entities.Patient patient, CancellationToken ct = default)
    {
        await _context.Patients.AddAsync(patient, ct);
        return patient;
    }

    public Task UpdateAsync(Domain.Entities.Patient patient, CancellationToken ct = default)
    {
        _context.Patients.Update(patient);
        return Task.CompletedTask;
    }

    public async Task<bool> ExistsByUserIdAsync(Guid userId, CancellationToken ct = default)
    {
        return await _context.Patients.AnyAsync(p => p.UserId == userId, ct);
    }

    public async Task<string> GeneratePatientNumberAsync(CancellationToken ct = default)
    {
        var lastPatient = await _context.Patients
            .IgnoreQueryFilters()
            .OrderByDescending(p => p.PatientNumber)
            .FirstOrDefaultAsync(ct);

        if (lastPatient is null)
            return "PAT-000001";

        var lastNumber = int.Parse(lastPatient.PatientNumber.Replace("PAT-", ""));
        return $"PAT-{lastNumber + 1:D6}";
    }
}
