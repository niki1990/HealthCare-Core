using HealthCare.Appointment.Domain.Entities;

namespace HealthCare.Appointment.Domain.Interfaces;

public interface IAppointmentRepository
{
    Task<Domain.Entities.Appointment?> GetByIdAsync(Guid appointmentId, CancellationToken ct = default);
    Task<IReadOnlyList<Domain.Entities.Appointment>> GetAllAsync(CancellationToken ct = default);
    Task<Domain.Entities.Appointment> AddAsync(Domain.Entities.Appointment appointment, CancellationToken ct = default);
    Task UpdateAsync(Domain.Entities.Appointment appointment, CancellationToken ct = default);
    Task<bool> ExistsByAppointmentNumberAsync(string appointmentNumber, CancellationToken ct = default);
    Task<bool> HasConflictingAppointmentAsync(Guid doctorId, DateOnly date, TimeOnly startTime, TimeOnly endTime, CancellationToken ct = default);
}
