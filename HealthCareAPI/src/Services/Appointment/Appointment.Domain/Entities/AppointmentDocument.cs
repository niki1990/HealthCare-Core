using HealthCare.SharedKernel.Domain;

namespace HealthCare.Appointment.Domain.Entities;

public class AppointmentDocument : BaseEntity
{
    public Guid AppointmentDocumentId { get; set; }
    public Guid AppointmentId { get; set; }
    public string DocumentType { get; set; } = string.Empty;
    public string DocumentName { get; set; } = string.Empty;
    public string FileUrl { get; set; } = string.Empty;
    public long? FileSizeBytes { get; set; }
    public string? MimeType { get; set; }
    public DateTime UploadedAt { get; set; }
    public string UploadedBy { get; set; } = string.Empty;

    // Navigation properties
    public Appointment Appointment { get; set; } = null!;
}
