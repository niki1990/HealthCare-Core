using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentType : BaseEntity
{
    public Guid AppointmentTypeId { get; set; }
    public string TypeCode { get; set; } = string.Empty;
    public string TypeName { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int DefaultDurationMinutes { get; set; }
    public bool IsTelemedicine { get; set; }
    public bool RequiresPreAuth { get; set; }
    public bool IsActive { get; set; }
}
