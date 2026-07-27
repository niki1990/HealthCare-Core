using System.Security.Cryptography;
using HealthCare.Auth.Domain.Interfaces;
using Microsoft.AspNetCore.Cryptography.KeyDerivation;

namespace HealthCare.Auth.Infrastructure.Services;

public sealed class PasswordHasher : IPasswordHasher
{
    public (string hash, string salt) HashPassword(string password)
    {
        var saltBytes = new byte[32];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(saltBytes);

        var salt = Convert.ToBase64String(saltBytes);
        var hash = Hash(password, saltBytes);

        return (hash, salt);
    }

    public bool VerifyPassword(string password, string hash, string salt)
    {
        var saltBytes = Convert.FromBase64String(salt);
        var computedHash = Hash(password, saltBytes);
        return computedHash == hash;
    }

    private static string Hash(string password, byte[] salt)
    {
        var hashed = KeyDerivation.Pbkdf2(
            password: password,
            salt: salt,
            prf: KeyDerivationPrf.HMACSHA256,
            iterationCount: 100_000,
            numBytesRequested: 64);

        return Convert.ToBase64String(hashed);
    }
}
