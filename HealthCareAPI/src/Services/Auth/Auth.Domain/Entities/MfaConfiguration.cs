using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.Domain.Entities;

public class MfaConfiguration : BaseEntity
{
    public Guid MfaConfigId { get; set; }
    public Guid UserId { get; set; }
    public string MfaType { get; set; } = string.Empty;
    public string? SecretKey { get; set; }
    public bool IsEnabled { get; set; }
    public string? BackupCodesJson { get; set; }

    // Navigation properties
    public User User { get; set; } = null!;
}
