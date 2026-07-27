using HealthCare.Patient.Application.DTOs;
using HealthCare.Patient.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Patient.Application.Queries.GetPatientById;

public sealed class GetPatientByIdHandler : IRequestHandler<GetPatientByIdQuery, Result<PatientDetailDto>>
{
    private readonly IPatientRepository _patientRepository;

    public GetPatientByIdHandler(IPatientRepository patientRepository)
    {
        _patientRepository = patientRepository;
    }

    public async Task<Result<PatientDetailDto>> Handle(GetPatientByIdQuery request, CancellationToken ct)
    {
        var patient = await _patientRepository.GetByIdAsync(request.PatientId, ct);
        if (patient is null)
            return Result.Failure<PatientDetailDto>("Patient not found.");

        var dto = new PatientDetailDto(
            patient.PatientId,
            patient.UserId,
            patient.PatientNumber,
            patient.FirstName,
            patient.MiddleName,
            patient.LastName,
            patient.DateOfBirth,
            patient.Gender?.GenderName ?? string.Empty,
            patient.MaritalStatus?.StatusName,
            patient.BloodType?.BloodTypeName,
            patient.NationalId,
            patient.Nationality,
            patient.PrimaryPhone,
            patient.SecondaryPhone,
            patient.Email,
            patient.AddressLine1,
            patient.AddressLine2,
            patient.City,
            patient.State,
            patient.PostalCode,
            patient.Country,
            patient.IsActive,
            patient.RegistrationDate,
            patient.ProfilePhotoUrl,
            patient.EmergencyContacts.Select(ec => new EmergencyContactDto(
                ec.EmergencyContactId, ec.FirstName, ec.LastName,
                ec.Relationship, ec.PrimaryPhone, ec.IsPrimary)).ToList(),
            patient.Allergies.Where(a => a.IsActive).Select(a => new AllergyDto(
                a.PatientAllergyId, a.AllergenName, a.AllergyType?.TypeName ?? string.Empty,
                a.AllergySeverity?.SeverityName ?? string.Empty, a.ReactionDescription, a.IsActive)).ToList(),
            patient.Medications.Where(m => m.IsCurrentlyTaking).Select(m => new MedicationDto(
                m.PatientMedicationId, m.Medication?.MedicationName ?? string.Empty,
                m.Dosage, m.Frequency, m.StartDate, m.EndDate, m.IsCurrentlyTaking)).ToList());

        return Result.Success(dto);
    }
}
