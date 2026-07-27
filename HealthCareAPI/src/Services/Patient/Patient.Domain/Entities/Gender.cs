using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class Gender : BaseEntity
{
    public Guid GenderId { get; set; }
    public string GenderCode { get; set; } = string.Empty;
    public string GenderName { get; set; } = string.Empty;
}
