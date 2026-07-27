using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.Domain.Entities;

public class UserClaim : BaseEntity
{
    public Guid UserClaimId { get; set; }
    public Guid UserId { get; set; }
    public string ClaimType { get; set; } = string.Empty;
    public string ClaimValue { get; set; } = string.Empty;

    // Navigation properties
    public User User { get; set; } = null!;
}
