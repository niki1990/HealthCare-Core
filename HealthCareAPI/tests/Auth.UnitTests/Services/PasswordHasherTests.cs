using HealthCare.Auth.Infrastructure.Services;

namespace HealthCare.Auth.UnitTests.Services;

/// <summary>
/// Unit tests for PasswordHasher - demonstrates:
/// 1. Testing infrastructure services without mocking
/// 2. Security-related assertions
/// 3. Idempotency and consistency checks
/// </summary>
public class PasswordHasherTests
{
    private readonly PasswordHasher _hasher;

    public PasswordHasherTests()
    {
        _hasher = new PasswordHasher();
    }

    [Fact]
    public void HashPassword_ReturnsNonEmptyHashAndSalt()
    {
        // Act
        var (hash, salt) = _hasher.HashPassword("MySecurePassword!");

        // Assert
        hash.Should().NotBeNullOrEmpty();
        salt.Should().NotBeNullOrEmpty();
    }

    [Fact]
    public void HashPassword_GeneratesDifferentSalts_ForSamePassword()
    {
        // Act
        var (hash1, salt1) = _hasher.HashPassword("SamePassword");
        var (hash2, salt2) = _hasher.HashPassword("SamePassword");

        // Assert - Same password should produce different hashes
        salt1.Should().NotBe(salt2);
        hash1.Should().NotBe(hash2);
    }

    [Fact]
    public void VerifyPassword_WithCorrectPassword_ReturnsTrue()
    {
        // Arrange
        var password = "TestP@ssword123!";
        var (hash, salt) = _hasher.HashPassword(password);

        // Act
        var result = _hasher.VerifyPassword(password, hash, salt);

        // Assert
        result.Should().BeTrue();
    }

    [Fact]
    public void VerifyPassword_WithWrongPassword_ReturnsFalse()
    {
        // Arrange
        var (hash, salt) = _hasher.HashPassword("CorrectPassword");

        // Act
        var result = _hasher.VerifyPassword("WrongPassword", hash, salt);

        // Assert
        result.Should().BeFalse();
    }

    [Theory]
    [InlineData("short")]
    [InlineData("a very long password with special chars !@#$%^&*()")]
    [InlineData("Unicode: ñ, ü, 你好")]
    public void HashAndVerify_WorksWithVariousPasswords(string password)
    {
        // Arrange & Act
        var (hash, salt) = _hasher.HashPassword(password);
        var verified = _hasher.VerifyPassword(password, hash, salt);

        // Assert
        verified.Should().BeTrue();
    }
}
