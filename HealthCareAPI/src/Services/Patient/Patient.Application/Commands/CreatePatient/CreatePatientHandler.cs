using HealthCare.Patient.Application.DTOs;
using HealthCare.Patient.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Patient.Application.Commands.CreatePatient;

public sealed class CreatePatientHandler : IRequestHandler<CreatePatientCommand, Result<PatientDto>>
{
    private readonly IPatientRepository _patientRepository;
    private readonly IUnitOfWork _unitOfWork;

    public CreatePatientHandler(IPatientRepository patientRepository, IUnitOfWork unitOfWork)
    {
        _patientRepository = patientRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<PatientDto>> Handle(CreatePatientCommand request, CancellationToken ct)
    {
        if (await _patientRepository.ExistsByUserIdAsync(request.UserId, ct))
            return Result.Failure<PatientDto>("A patient record already exists for this user.");

        var patientNumber = await _patientRepository.GeneratePatientNumberAsync(ct);

        var patient = new Domain.Entities.Patient
        {
            PatientId = Guid.NewGuid(),
            UserId = request.UserId,
            PatientNumber = patientNumber,
            FirstName = request.FirstName,
            MiddleName = request.MiddleName,
            LastName = request.LastName,
            DateOfBirth = request.DateOfBirth,
            GenderId = request.GenderId,
            MaritalStatusId = request.MaritalStatusId,
            BloodTypeId = request.BloodTypeId,
            NationalId = request.NationalId,
            Nationality = request.Nationality,
            PrimaryPhone = request.PrimaryPhone,
            SecondaryPhone = request.SecondaryPhone,
            Email = request.Email,
            AddressLine1 = request.AddressLine1,
            AddressLine2 = request.AddressLine2,
            City = request.City,
            State = request.State,
            PostalCode = request.PostalCode,
            Country = request.Country,
            IsActive = true,
            RegistrationDate = DateTime.UtcNow,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = request.UserId.ToString()
        };

        await _patientRepository.AddAsync(patient, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new PatientDto(
            patient.PatientId,
            patient.PatientNumber,
            patient.FirstName,
            patient.MiddleName,
            patient.LastName,
            patient.DateOfBirth,
            string.Empty,
            null,
            null,
            patient.PrimaryPhone,
            patient.Email,
            patient.City,
            patient.State,
            patient.Country,
            patient.IsActive,
            patient.RegistrationDate));
    }
}
