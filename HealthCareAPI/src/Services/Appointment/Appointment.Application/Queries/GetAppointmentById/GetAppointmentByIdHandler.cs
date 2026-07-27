using HealthCare.Appointment.Application.DTOs;
using HealthCare.Appointment.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Appointment.Application.Queries.GetAppointmentById;

public sealed class GetAppointmentByIdHandler : IRequestHandler<GetAppointmentByIdQuery, Result<AppointmentDto>>
{
    private readonly IAppointmentRepository _appointmentRepository;

    public GetAppointmentByIdHandler(IAppointmentRepository appointmentRepository)
    {
        _appointmentRepository = appointmentRepository;
    }

    public async Task<Result<AppointmentDto>> Handle(GetAppointmentByIdQuery request, CancellationToken ct)
    {
        var appointment = await _appointmentRepository.GetByIdAsync(request.AppointmentId, ct);

        if (appointment is null)
            return Result.Failure<AppointmentDto>("Appointment not found.");

        var dto = new AppointmentDto(
            appointment.AppointmentId,
            appointment.AppointmentNumber,
            appointment.PatientId,
            appointment.DoctorId,
            appointment.AvailabilitySlotId,
            appointment.AppointmentTypeId,
            appointment.AppointmentType?.TypeName,
            appointment.AppointmentStatusId,
            appointment.AppointmentStatus?.StatusName,
            appointment.AppointmentDate,
            appointment.StartTime,
            appointment.EndTime,
            appointment.DurationMinutes,
            appointment.ChiefComplaint,
            appointment.SpecialtyId,
            appointment.RoomNumber,
            appointment.IsTelemedicine,
            appointment.TelemedicineUrl,
            appointment.IsRecurring,
            appointment.RecurrencePatternId,
            appointment.ParentAppointmentId,
            appointment.RecurrenceEndDate,
            appointment.BookedBy,
            appointment.BookedAt,
            appointment.ConfirmedAt,
            appointment.ReminderSentAt,
            appointment.PatientNotes,
            appointment.InternalNotes,
            appointment.CreatedDate);

        return Result.Success(dto);
    }
}
