using HealthCare.Patient.Application.DTOs;
using HealthCare.Patient.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Patient.Application.Queries.GetPatients;

public sealed class GetPatientsHandler : IRequestHandler<GetPatientsQuery, Result<PagedResult<PatientDto>>>
{
    private readonly IPatientRepository _patientRepository;

    public GetPatientsHandler(IPatientRepository patientRepository)
    {
        _patientRepository = patientRepository;
    }

    public async Task<Result<PagedResult<PatientDto>>> Handle(GetPatientsQuery request, CancellationToken ct)
    {
        var pagedResult = await _patientRepository.GetPagedAsync(
            request.PageNumber, request.PageSize, request.SearchTerm, ct);

        var dtos = pagedResult.Items.Select(p => new PatientDto(
            p.PatientId,
            p.PatientNumber,
            p.FirstName,
            p.MiddleName,
            p.LastName,
            p.DateOfBirth,
            p.Gender?.GenderName ?? string.Empty,
            p.MaritalStatus?.StatusName,
            p.BloodType?.BloodTypeName,
            p.PrimaryPhone,
            p.Email,
            p.City,
            p.State,
            p.Country,
            p.IsActive,
            p.RegistrationDate)).ToList();

        return Result.Success(new PagedResult<PatientDto>(
            dtos, pagedResult.TotalCount, pagedResult.PageNumber, pagedResult.PageSize));
    }
}
