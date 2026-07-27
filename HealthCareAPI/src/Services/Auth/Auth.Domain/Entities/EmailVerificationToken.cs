using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.Domain.Entities;

public class EmailVerificationToken : BaseEntity
{
    public Guid EmailVerificationTokenId { get; set; }
    public Guid UserId { get; set; }
    public string Email { get; set; } = string.Empty;
    public string TokenHash { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public DateTime? VerifiedAt { get; set; }
    public bool IsVerified { get; set; }

    // Navigation properties
    public User User { get; set; } = null!;

    public bool IsExpired => DateTime.UtcNow >= ExpiresAt;
    public bool IsValid => !IsVerified && !IsExpired;
}
