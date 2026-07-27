using HealthCare.Appointment.Application.DTOs;
using HealthCare.Appointment.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Appointment.Application.Commands.BookAppointment;

public sealed class BookAppointmentHandler : IRequestHandler<BookAppointmentCommand, Result<AppointmentDto>>
{
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IUnitOfWork _unitOfWork;

    public BookAppointmentHandler(IAppointmentRepository appointmentRepository, IUnitOfWork unitOfWork)
    {
        _appointmentRepository = appointmentRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<AppointmentDto>> Handle(BookAppointmentCommand request, CancellationToken ct)
    {
        var hasConflict = await _appointmentRepository.HasConflictingAppointmentAsync(
            request.DoctorId, request.AppointmentDate, request.StartTime, request.EndTime, ct);

        if (hasConflict)
            return Result.Failure<AppointmentDto>("The doctor already has an appointment during this time slot.");

        var appointmentNumber = $"APT-{DateTime.UtcNow:yyyyMMdd}-{Guid.NewGuid().ToString()[..8].ToUpper()}";

        var appointment = new Domain.Entities.Appointment
        {
            AppointmentId = Guid.NewGuid(),
            AppointmentNumber = appointmentNumber,
            PatientId = request.PatientId,
            DoctorId = request.DoctorId,
            AvailabilitySlotId = request.AvailabilitySlotId,
            AppointmentTypeId = request.AppointmentTypeId,
            AppointmentStatusId = request.AppointmentStatusId,
            AppointmentDate = request.AppointmentDate,
            StartTime = request.StartTime,
            EndTime = request.EndTime,
            DurationMinutes = request.DurationMinutes,
            ChiefComplaint = request.ChiefComplaint,
            SpecialtyId = request.SpecialtyId,
            RoomNumber = request.RoomNumber,
            IsTelemedicine = request.IsTelemedicine,
            TelemedicineUrl = request.TelemedicineUrl,
            IsRecurring = request.IsRecurring,
            RecurrencePatternId = request.RecurrencePatternId,
            ParentAppointmentId = request.ParentAppointmentId,
            RecurrenceEndDate = request.RecurrenceEndDate,
            BookedBy = "system",
            BookedAt = DateTime.UtcNow,
            PatientNotes = request.PatientNotes,
            InternalNotes = request.InternalNotes,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "system"
        };

        await _appointmentRepository.AddAsync(appointment, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new AppointmentDto(
            appointment.AppointmentId,
            appointment.AppointmentNumber,
            appointment.PatientId,
            appointment.DoctorId,
            appointment.AvailabilitySlotId,
            appointment.AppointmentTypeId,
            null,
            appointment.AppointmentStatusId,
            null,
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
            appointment.CreatedDate));
    }
}
