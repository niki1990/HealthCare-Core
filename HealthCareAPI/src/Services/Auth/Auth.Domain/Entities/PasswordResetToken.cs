using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.Domain.Entities;

public class PasswordResetToken : BaseEntity
{
    public Guid PasswordResetTokenId { get; set; }
    public Guid UserId { get; set; }
    public string TokenHash { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public DateTime? UsedAt { get; set; }
    public bool IsUsed { get; set; }
    public string? IpAddress { get; set; }

    // Navigation properties
    public User User { get; set; } = null!;

    public bool IsExpired => DateTime.UtcNow >= ExpiresAt;
    public bool IsValid => !IsUsed && !IsExpired;
}
