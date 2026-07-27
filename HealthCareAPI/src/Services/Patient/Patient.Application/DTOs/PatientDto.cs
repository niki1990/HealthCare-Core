namespace HealthCare.Patient.Application.DTOs;

public record PatientDto(
    Guid PatientId,
    string PatientNumber,
    string FirstName,
    string? MiddleName,
    string LastName,
    DateOnly DateOfBirth,
    string GenderName,
    string? MaritalStatusName,
    string? BloodTypeName,
    string PrimaryPhone,
    string? Email,
    string? City,
    string? State,
    string? Country,
    bool IsActive,
    DateTime RegistrationDate);

public record PatientDetailDto(
    Guid PatientId,
    Guid UserId,
    string PatientNumber,
    string FirstName,
    string? MiddleName,
    string LastName,
    DateOnly DateOfBirth,
    string GenderName,
    string? MaritalStatusName,
    string? BloodTypeName,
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
    string? Country,
    bool IsActive,
    DateTime RegistrationDate,
    string? ProfilePhotoUrl,
    IReadOnlyList<EmergencyContactDto> EmergencyContacts,
    IReadOnlyList<AllergyDto> Allergies,
    IReadOnlyList<MedicationDto> Medications);

public record EmergencyContactDto(
    Guid EmergencyContactId,
    string FirstName,
    string LastName,
    string Relationship,
    string PrimaryPhone,
    bool IsPrimary);

public record AllergyDto(
    Guid PatientAllergyId,
    string AllergenName,
    string AllergyTypeName,
    string SeverityName,
    string? ReactionDescription,
    bool IsActive);

public record MedicationDto(
    Guid PatientMedicationId,
    string MedicationName,
    string Dosage,
    string Frequency,
    DateOnly StartDate,
    DateOnly? EndDate,
    bool IsCurrentlyTaking);

public record VitalSignDto(
    Guid VitalSignId,
    DateTime RecordedAt,
    string RecordedBy,
    decimal? HeightCm,
    decimal? WeightKg,
    decimal? BmiValue,
    decimal? TemperatureCelsius,
    int? BloodPressureSystolic,
    int? BloodPressureDiastolic,
    int? HeartRateBpm,
    int? RespiratoryRateRpm,
    decimal? OxygenSaturationPct,
    decimal? BloodGlucoseMgDl);
