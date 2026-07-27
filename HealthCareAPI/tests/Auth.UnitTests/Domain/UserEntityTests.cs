using HealthCare.Auth.Domain.Entities;

namespace HealthCare.Auth.UnitTests.Domain;

/// <summary>
/// Unit tests for domain entity behavior - demonstrates:
/// 1. Testing domain logic/methods
/// 2. State change verification
/// 3. Business rule enforcement
/// </summary>
public class UserEntityTests
{
    [Fact]
    public void RecordLogin_ResetsFailedAttempts_AndUpdatesLastLoginDate()
    {
        // Arrange
        var user = new User
        {
            FailedLoginAttempts = 3,
            IsLocked = true,
            LockoutEnd = DateTime.UtcNow.AddMinutes(30)
        };

        // Act
        user.RecordLogin();

        // Assert
        user.FailedLoginAttempts.Should().Be(0);
        user.IsLocked.Should().BeFalse();
        user.LockoutEnd.Should().BeNull();
        user.LastLoginDate.Should().BeCloseTo(DateTime.UtcNow, TimeSpan.FromSeconds(1));
    }

    [Fact]
    public void RecordFailedLogin_IncrementsAttempts()
    {
        // Arrange
        var user = new User { FailedLoginAttempts = 0 };

        // Act
        user.RecordFailedLogin();

        // Assert
        user.FailedLoginAttempts.Should().Be(1);
        user.IsLocked.Should().BeFalse();
    }

    [Fact]
    public void RecordFailedLogin_LocksAccount_AfterMaxAttempts()
    {
        // Arrange
        var user = new User { FailedLoginAttempts = 4 }; // One more = 5 = locked

        // Act
        user.RecordFailedLogin(maxAttempts: 5, lockoutMinutes: 15);

        // Assert
        user.FailedLoginAttempts.Should().Be(5);
        user.IsLocked.Should().BeTrue();
        user.LockoutEnd.Should().NotBeNull();
        user.LockoutEnd.Should().BeCloseTo(DateTime.UtcNow.AddMinutes(15), TimeSpan.FromSeconds(2));
    }

    [Fact]
    public void IsLockedOut_ReturnsTrue_WhenLockedAndNotExpired()
    {
        // Arrange
        var user = new User
        {
            IsLocked = true,
            LockoutEnd = DateTime.UtcNow.AddMinutes(10)
        };

        // Act & Assert
        user.IsLockedOut().Should().BeTrue();
    }

    [Fact]
    public void IsLockedOut_ReturnsFalse_WhenLockoutExpired()
    {
        // Arrange
        var user = new User
        {
            IsLocked = true,
            LockoutEnd = DateTime.UtcNow.AddMinutes(-1) // Expired
        };

        // Act & Assert
        user.IsLockedOut().Should().BeFalse();
    }

    [Fact]
    public void IsLockedOut_ReturnsFalse_WhenNotLocked()
    {
        // Arrange
        var user = new User { IsLocked = false };

        // Act & Assert
        user.IsLockedOut().Should().BeFalse();
    }

    [Fact]
    public void FullName_ReturnsCorrectFormat()
    {
        // Arrange
        var user = new User { FirstName = "John", LastName = "Doe" };

        // Act & Assert
        user.FullName.Should().Be("John Doe");
    }
}
