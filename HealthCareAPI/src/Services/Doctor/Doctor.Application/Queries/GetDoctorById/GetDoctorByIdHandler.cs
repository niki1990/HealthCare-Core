using HealthCare.Doctor.Application.DTOs;
using HealthCare.Doctor.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Doctor.Application.Queries.GetDoctorById;

public sealed class GetDoctorByIdHandler : IRequestHandler<GetDoctorByIdQuery, Result<DoctorDto>>
{
    private readonly IDoctorRepository _doctorRepository;

    public GetDoctorByIdHandler(IDoctorRepository doctorRepository)
    {
        _doctorRepository = doctorRepository;
    }

    public async Task<Result<DoctorDto>> Handle(GetDoctorByIdQuery request, CancellationToken ct)
    {
        var doctor = await _doctorRepository.GetByIdAsync(request.DoctorId, ct);

        if (doctor is null)
            return Result.Failure<DoctorDto>("Doctor not found.");

        var dto = new DoctorDto(
            doctor.DoctorId,
            doctor.UserId,
            doctor.DoctorNumber,
            doctor.FirstName,
            doctor.MiddleName,
            doctor.LastName,
            doctor.Title,
            doctor.Suffix,
            doctor.DepartmentId,
            doctor.Department?.DepartmentName,
            doctor.PrimarySpecialtyId,
            doctor.PrimarySpecialty?.SpecialtyName,
            doctor.LicenseNumber,
            doctor.LicenseState,
            doctor.LicenseExpiryDate,
            doctor.NpiNumber,
            doctor.DeaNumber,
            doctor.DateOfBirth,
            doctor.GenderCode,
            doctor.PrimaryPhone,
            doctor.SecondaryPhone,
            doctor.Email,
            doctor.Biography,
            doctor.ProfilePhotoUrl,
            doctor.YearsOfExperience,
            doctor.ConsultationFee,
            doctor.FollowUpFee,
            doctor.IsActive,
            doctor.IsAcceptingPatients,
            doctor.JoinDate,
            doctor.CreatedDate);

        return Result.Success(dto);
    }
}
