using HealthCare.Doctor.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Doctor.Application.Commands.CreateDoctor;

public record CreateDoctorCommand(
    Guid UserId,
    string DoctorNumber,
    string FirstName,
    string? MiddleName,
    string LastName,
    string? Title,
    string? Suffix,
    Guid DepartmentId,
    Guid PrimarySpecialtyId,
    string LicenseNumber,
    string? LicenseState,
    DateOnly LicenseExpiryDate,
    string? NpiNumber,
    string? DeaNumber,
    DateOnly? DateOfBirth,
    string? GenderCode,
    string PrimaryPhone,
    string? SecondaryPhone,
    string Email,
    string? Biography,
    string? ProfilePhotoUrl,
    int? YearsOfExperience,
    decimal ConsultationFee,
    decimal FollowUpFee,
    bool IsAcceptingPatients,
    DateOnly JoinDate) : IRequest<Result<DoctorDto>>;
