using HealthCare.Doctor.Application.DTOs;
using HealthCare.Doctor.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Doctor.Application.Queries.GetDoctors;

public sealed class GetDoctorsHandler : IRequestHandler<GetDoctorsQuery, Result<IReadOnlyList<DoctorListDto>>>
{
    private readonly IDoctorRepository _doctorRepository;

    public GetDoctorsHandler(IDoctorRepository doctorRepository)
    {
        _doctorRepository = doctorRepository;
    }

    public async Task<Result<IReadOnlyList<DoctorListDto>>> Handle(GetDoctorsQuery request, CancellationToken ct)
    {
        var doctors = await _doctorRepository.GetAllAsync(ct);

        var dtos = doctors.Select(d => new DoctorListDto(
            d.DoctorId,
            d.DoctorNumber,
            d.FirstName,
            d.LastName,
            d.Title,
            d.Department?.DepartmentName,
            d.PrimarySpecialty?.SpecialtyName,
            d.Email,
            d.PrimaryPhone,
            d.ConsultationFee,
            d.IsActive,
            d.IsAcceptingPatients)).ToList();

        return Result.Success<IReadOnlyList<DoctorListDto>>(dtos);
    }
}
