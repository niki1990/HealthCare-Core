using HealthCare.Patient.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Patient.Application.Queries.GetPatients;

public record GetPatientsQuery(
    int PageNumber = 1,
    int PageSize = 20,
    string? SearchTerm = null) : IRequest<Result<PagedResult<PatientDto>>>;
