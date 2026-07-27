using HealthCare.Appointment.Domain.Interfaces;
using HealthCare.Appointment.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Appointment.Infrastructure.Repositories;

public sealed class AppointmentRepository : IAppointmentRepository
{
    private readonly AppointmentDbContext _context;

    public AppointmentRepository(AppointmentDbContext context)
    {
        _context = context;
    }

    public async Task<Domain.Entities.Appointment?> GetByIdAsync(Guid appointmentId, CancellationToken ct = default)
    {
        return await _context.Appointments
            .Include(a => a.AppointmentType)
            .Include(a => a.AppointmentStatus)
            .Include(a => a.RecurrencePattern)
            .FirstOrDefaultAsync(a => a.AppointmentId == appointmentId, ct);
    }

    public async Task<IReadOnlyList<Domain.Entities.Appointment>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Appointments
            .Include(a => a.AppointmentType)
            .Include(a => a.AppointmentStatus)
            .AsNoTracking()
            .ToListAsync(ct);
    }

    public async Task<Domain.Entities.Appointment> AddAsync(Domain.Entities.Appointment appointment, CancellationToken ct = default)
    {
        await _context.Appointments.AddAsync(appointment, ct);
        return appointment;
    }

    public Task UpdateAsync(Domain.Entities.Appointment appointment, CancellationToken ct = default)
    {
        _context.Appointments.Update(appointment);
        return Task.CompletedTask;
    }

    public async Task<bool> ExistsByAppointmentNumberAsync(string appointmentNumber, CancellationToken ct = default)
    {
        return await _context.Appointments.AnyAsync(a => a.AppointmentNumber == appointmentNumber, ct);
    }

    public async Task<bool> HasConflictingAppointmentAsync(Guid doctorId, DateOnly date, TimeOnly startTime, TimeOnly endTime, CancellationToken ct = default)
    {
        return await _context.Appointments.AnyAsync(a =>
            a.DoctorId == doctorId &&
            a.AppointmentDate == date &&
            a.StartTime < endTime &&
            a.EndTime > startTime, ct);
    }
}
