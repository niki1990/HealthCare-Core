using HealthCare.Patient.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Patient.Application.Queries.GetPatientById;

public record GetPatientByIdQuery(Guid PatientId) : IRequest<Result<PatientDetailDto>>;
