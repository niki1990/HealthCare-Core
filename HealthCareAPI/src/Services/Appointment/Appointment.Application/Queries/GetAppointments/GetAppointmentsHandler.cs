using HealthCare.Appointment.Application.DTOs;
using HealthCare.Appointment.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Appointment.Application.Queries.GetAppointments;

public sealed class GetAppointmentsHandler : IRequestHandler<GetAppointmentsQuery, Result<IReadOnlyList<AppointmentListDto>>>
{
    private readonly IAppointmentRepository _appointmentRepository;

    public GetAppointmentsHandler(IAppointmentRepository appointmentRepository)
    {
        _appointmentRepository = appointmentRepository;
    }

    public async Task<Result<IReadOnlyList<AppointmentListDto>>> Handle(GetAppointmentsQuery request, CancellationToken ct)
    {
        var appointments = await _appointmentRepository.GetAllAsync(ct);

        var dtos = appointments.Select(a => new AppointmentListDto(
            a.AppointmentId,
            a.AppointmentNumber,
            a.PatientId,
            a.DoctorId,
            a.AppointmentType?.TypeName,
            a.AppointmentStatus?.StatusName,
            a.AppointmentDate,
            a.StartTime,
            a.EndTime,
            a.DurationMinutes,
            a.IsTelemedicine,
            a.RoomNumber)).ToList();

        return Result.Success<IReadOnlyList<AppointmentListDto>>(dtos);
    }
}
