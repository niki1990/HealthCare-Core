using HealthCare.Doctor.Domain.Entities;

namespace HealthCare.Doctor.Domain.Interfaces;

public interface IDoctorRepository
{
    Task<Entities.Doctor?> GetByIdAsync(Guid doctorId, CancellationToken ct = default);
    Task<IReadOnlyList<Entities.Doctor>> GetAllAsync(CancellationToken ct = default);
    Task<Entities.Doctor> AddAsync(Entities.Doctor doctor, CancellationToken ct = default);
    Task UpdateAsync(Entities.Doctor doctor, CancellationToken ct = default);
    Task<bool> ExistsByEmailAsync(string email, CancellationToken ct = default);
    Task<bool> ExistsByLicenseNumberAsync(string licenseNumber, CancellationToken ct = default);
    Task<bool> ExistsByDoctorNumberAsync(string doctorNumber, CancellationToken ct = default);
}
