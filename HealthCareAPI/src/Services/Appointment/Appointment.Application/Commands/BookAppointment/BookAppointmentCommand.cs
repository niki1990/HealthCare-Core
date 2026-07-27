using HealthCare.Appointment.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Appointment.Application.Commands.BookAppointment;

public record BookAppointmentCommand(
    Guid PatientId,
    Guid DoctorId,
    Guid? AvailabilitySlotId,
    Guid AppointmentTypeId,
    Guid AppointmentStatusId,
    DateOnly AppointmentDate,
    TimeOnly StartTime,
    TimeOnly EndTime,
    int DurationMinutes,
    string? ChiefComplaint,
    Guid? SpecialtyId,
    string? RoomNumber,
    bool IsTelemedicine,
    string? TelemedicineUrl,
    bool IsRecurring,
    Guid? RecurrencePatternId,
    Guid? ParentAppointmentId,
    DateOnly? RecurrenceEndDate,
    string? PatientNotes,
    string? InternalNotes) : IRequest<Result<AppointmentDto>>;
