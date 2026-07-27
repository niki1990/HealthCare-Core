using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class VitalSign : BaseEntity
{
    public Guid VitalSignId { get; set; }
    public Guid PatientId { get; set; }
    public DateTime RecordedAt { get; set; }
    public string RecordedBy { get; set; } = string.Empty;
    public decimal? HeightCm { get; set; }
    public decimal? WeightKg { get; set; }
    public decimal? BmiValue { get; set; }
    public decimal? TemperatureCelsius { get; set; }
    public int? BloodPressureSystolic { get; set; }
    public int? BloodPressureDiastolic { get; set; }
    public int? HeartRateBpm { get; set; }
    public int? RespiratoryRateRpm { get; set; }
    public decimal? OxygenSaturationPct { get; set; }
    public decimal? BloodGlucoseMgDl { get; set; }
    public string? Notes { get; set; }

    public Patient Patient { get; set; } = null!;
}
