using HealthCare.Appointment.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Appointment.Application.Queries.GetAppointments;

public record GetAppointmentsQuery : IRequest<Result<IReadOnlyList<AppointmentListDto>>>;
