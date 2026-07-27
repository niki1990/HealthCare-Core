using HealthCare.Patient.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Patient.Application.Commands.CreatePatient;

public record CreatePatientCommand(
    Guid UserId,
    string FirstName,
    string? MiddleName,
    string LastName,
    DateOnly DateOfBirth,
    Guid GenderId,
    Guid? MaritalStatusId,
    Guid? BloodTypeId,
    string? NationalId,
    string? Nationality,
    string PrimaryPhone,
    string? SecondaryPhone,
    string? Email,
    string? AddressLine1,
    string? AddressLine2,
    string? City,
    string? State,
    string? PostalCode,
    string? Country) : IRequest<Result<PatientDto>>;
