using HealthCare.Doctor.Application.DTOs;
using HealthCare.Doctor.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Doctor.Application.Commands.CreateDoctor;

public sealed class CreateDoctorHandler : IRequestHandler<CreateDoctorCommand, Result<DoctorDto>>
{
    private readonly IDoctorRepository _doctorRepository;
    private readonly IUnitOfWork _unitOfWork;

    public CreateDoctorHandler(IDoctorRepository doctorRepository, IUnitOfWork unitOfWork)
    {
        _doctorRepository = doctorRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<DoctorDto>> Handle(CreateDoctorCommand request, CancellationToken ct)
    {
        if (await _doctorRepository.ExistsByEmailAsync(request.Email, ct))
            return Result.Failure<DoctorDto>("A doctor with this email already exists.");

        if (await _doctorRepository.ExistsByLicenseNumberAsync(request.LicenseNumber, ct))
            return Result.Failure<DoctorDto>("A doctor with this license number already exists.");

        if (await _doctorRepository.ExistsByDoctorNumberAsync(request.DoctorNumber, ct))
            return Result.Failure<DoctorDto>("A doctor with this doctor number already exists.");

        var doctor = new Domain.Entities.Doctor
        {
            DoctorId = Guid.NewGuid(),
            UserId = request.UserId,
            DoctorNumber = request.DoctorNumber,
            FirstName = request.FirstName,
            MiddleName = request.MiddleName,
            LastName = request.LastName,
            Title = request.Title,
            Suffix = request.Suffix,
            DepartmentId = request.DepartmentId,
            PrimarySpecialtyId = request.PrimarySpecialtyId,
            LicenseNumber = request.LicenseNumber,
            LicenseState = request.LicenseState,
            LicenseExpiryDate = request.LicenseExpiryDate,
            NpiNumber = request.NpiNumber,
            DeaNumber = request.DeaNumber,
            DateOfBirth = request.DateOfBirth,
            GenderCode = request.GenderCode,
            PrimaryPhone = request.PrimaryPhone,
            SecondaryPhone = request.SecondaryPhone,
            Email = request.Email,
            Biography = request.Biography,
            ProfilePhotoUrl = request.ProfilePhotoUrl,
            YearsOfExperience = request.YearsOfExperience,
            ConsultationFee = request.ConsultationFee,
            FollowUpFee = request.FollowUpFee,
            IsActive = true,
            IsAcceptingPatients = request.IsAcceptingPatients,
            JoinDate = request.JoinDate,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "system"
        };

        await _doctorRepository.AddAsync(doctor, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new DoctorDto(
            doctor.DoctorId,
            doctor.UserId,
            doctor.DoctorNumber,
            doctor.FirstName,
            doctor.MiddleName,
            doctor.LastName,
            doctor.Title,
            doctor.Suffix,
            doctor.DepartmentId,
            null,
            doctor.PrimarySpecialtyId,
            null,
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
            doctor.CreatedDate));
    }
}
