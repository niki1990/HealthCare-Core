using HealthCare.Auth.Domain.Entities;

namespace HealthCare.Auth.Domain.Interfaces;

public interface IJwtTokenService
{
    string GenerateAccessToken(User user, IReadOnlyList<string> roles, IReadOnlyList<string> permissions);
    string GenerateRefreshToken();
    string HashToken(string token);
}
