using HealthCare.Doctor.Domain.Interfaces;
using HealthCare.Doctor.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Doctor.Infrastructure.Repositories;

public sealed class DoctorRepository : IDoctorRepository
{
    private readonly DoctorDbContext _context;

    public DoctorRepository(DoctorDbContext context)
    {
        _context = context;
    }

    public async Task<Domain.Entities.Doctor?> GetByIdAsync(Guid doctorId, CancellationToken ct = default)
    {
        return await _context.Doctors
            .Include(d => d.Department)
            .Include(d => d.PrimarySpecialty)
            .Include(d => d.DoctorSpecialties).ThenInclude(ds => ds.Specialty)
            .Include(d => d.DoctorQualifications).ThenInclude(dq => dq.QualificationType)
            .FirstOrDefaultAsync(d => d.DoctorId == doctorId, ct);
    }

    public async Task<IReadOnlyList<Domain.Entities.Doctor>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Doctors
            .Include(d => d.Department)
            .Include(d => d.PrimarySpecialty)
            .AsNoTracking()
            .ToListAsync(ct);
    }

    public async Task<Domain.Entities.Doctor> AddAsync(Domain.Entities.Doctor doctor, CancellationToken ct = default)
    {
        await _context.Doctors.AddAsync(doctor, ct);
        return doctor;
    }

    public Task UpdateAsync(Domain.Entities.Doctor doctor, CancellationToken ct = default)
    {
        _context.Doctors.Update(doctor);
        return Task.CompletedTask;
    }

    public async Task<bool> ExistsByEmailAsync(string email, CancellationToken ct = default)
    {
        return await _context.Doctors.AnyAsync(d => d.Email == email, ct);
    }

    public async Task<bool> ExistsByLicenseNumberAsync(string licenseNumber, CancellationToken ct = default)
    {
        return await _context.Doctors.AnyAsync(d => d.LicenseNumber == licenseNumber, ct);
    }

    public async Task<bool> ExistsByDoctorNumberAsync(string doctorNumber, CancellationToken ct = default)
    {
        return await _context.Doctors.AnyAsync(d => d.DoctorNumber == doctorNumber, ct);
    }
}
