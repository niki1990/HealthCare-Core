using HealthCare.SharedKernel.Domain;

namespace HealthCare.Patient.Domain.Entities;

public class PatientDocument : BaseEntity
{
    public Guid PatientDocumentId { get; set; }
    public Guid PatientId { get; set; }
    public string DocumentType { get; set; } = string.Empty;
    public string DocumentName { get; set; } = string.Empty;
    public string FileUrl { get; set; } = string.Empty;
    public long? FileSizeBytes { get; set; }
    public string? MimeType { get; set; }
    public DateTime UploadedAt { get; set; }
    public string UploadedBy { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsConfidential { get; set; }

    public Patient Patient { get; set; } = null!;
}
