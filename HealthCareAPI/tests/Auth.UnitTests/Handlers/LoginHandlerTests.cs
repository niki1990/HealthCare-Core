using HealthCare.Auth.Application.Commands.Login;
using HealthCare.Auth.Application.DTOs;
using HealthCare.Auth.Domain.Entities;
using HealthCare.Auth.Domain.Interfaces;
using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.UnitTests.Handlers;

/// <summary>
/// Unit tests for LoginHandler - demonstrates:
/// 1. Testing authentication flows
/// 2. Mock callback setup (Callback/Returns with lambda)
/// 3. Testing side effects (failed login tracking)
/// 4. Multiple assertion patterns
/// </summary>
public class LoginHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly Mock<IRoleRepository> _roleRepositoryMock;
    private readonly Mock<IRefreshTokenRepository> _refreshTokenRepositoryMock;
    private readonly Mock<IPasswordHasher> _passwordHasherMock;
    private readonly Mock<IJwtTokenService> _jwtTokenServiceMock;
    private readonly Mock<IUnitOfWork> _unitOfWorkMock;
    private readonly LoginHandler _handler;

    public LoginHandlerTests()
    {
        _userRepositoryMock = new Mock<IUserRepository>();
        _roleRepositoryMock = new Mock<IRoleRepository>();
        _refreshTokenRepositoryMock = new Mock<IRefreshTokenRepository>();
        _passwordHasherMock = new Mock<IPasswordHasher>();
        _jwtTokenServiceMock = new Mock<IJwtTokenService>();
        _unitOfWorkMock = new Mock<IUnitOfWork>();

        _handler = new LoginHandler(
            _userRepositoryMock.Object,
            _roleRepositoryMock.Object,
            _refreshTokenRepositoryMock.Object,
            _passwordHasherMock.Object,
            _jwtTokenServiceMock.Object,
            _unitOfWorkMock.Object);
    }

    [Fact]
    public async Task Handle_WithValidCredentials_ReturnsAuthResponse()
    {
        // Arrange
        var command = new LoginCommand("john@example.com", "P@ssword1!", "127.0.0.1", "TestDevice");
        var user = CreateTestUser();

        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);
        _passwordHasherMock.Setup(x => x.VerifyPassword(command.Password, user.PasswordHash, user.PasswordSalt))
            .Returns(true);
        _roleRepositoryMock.Setup(x => x.GetUserRolesAsync(user.UserId, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new List<Role>
            {
                new() { RoleName = "Patient", RolePermissions = new List<RolePermission>() }
            });
        _jwtTokenServiceMock.Setup(x => x.GenerateAccessToken(
                It.IsAny<User>(), It.IsAny<IReadOnlyList<string>>(), It.IsAny<IReadOnlyList<string>>()))
            .Returns("jwt-access-token");
        _jwtTokenServiceMock.Setup(x => x.GenerateRefreshToken())
            .Returns("refresh-token-value");
        _jwtTokenServiceMock.Setup(x => x.HashToken(It.IsAny<string>()))
            .Returns("hashed-refresh-token");
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsSuccess.Should().BeTrue();
        result.Value.AccessToken.Should().Be("jwt-access-token");
        result.Value.RefreshToken.Should().Be("refresh-token-value");
        result.Value.User.Should().NotBeNull();
        result.Value.User.Email.Should().Be(user.Email);
        result.Value.User.Roles.Should().Contain("Patient");
    }

    [Fact]
    public async Task Handle_WithNonExistentUser_ReturnsFailure()
    {
        // Arrange
        var command = new LoginCommand("unknown@example.com", "pass", null, null);

        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync((User?)null);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        result.Errors.Should().Contain(e => e.Contains("Invalid email or password"));
    }

    [Fact]
    public async Task Handle_WithWrongPassword_IncrementsFailedAttempts()
    {
        // Arrange
        var command = new LoginCommand("john@example.com", "WrongPassword", null, null);
        var user = CreateTestUser();

        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);
        _passwordHasherMock.Setup(x => x.VerifyPassword(command.Password, user.PasswordHash, user.PasswordSalt))
            .Returns(false);
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        _userRepositoryMock.Verify(
            x => x.UpdateAsync(
                It.Is<User>(u => u.FailedLoginAttempts > 0),
                It.IsAny<CancellationToken>()),
            Times.Once,
            "Failed login attempts should be incremented");
    }

    [Fact]
    public async Task Handle_WithLockedAccount_ReturnsFailure()
    {
        // Arrange
        var command = new LoginCommand("john@example.com", "P@ssword1!", null, null);
        var user = CreateTestUser();
        user.IsLocked = true;
        user.LockoutEnd = DateTime.UtcNow.AddMinutes(30);

        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        result.Errors.Should().Contain(e => e.Contains("locked"));
    }

    [Fact]
    public async Task Handle_WithInactiveAccount_ReturnsFailure()
    {
        // Arrange
        var command = new LoginCommand("john@example.com", "P@ssword1!", null, null);
        var user = CreateTestUser();
        user.IsActive = false;

        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        result.Errors.Should().Contain(e => e.Contains("deactivated"));
    }

    [Fact]
    public async Task Handle_WithValidLogin_StoresRefreshToken()
    {
        // Arrange
        var command = new LoginCommand("john@example.com", "P@ssword1!", "192.168.1.1", "Chrome");
        var user = CreateTestUser();
        SetupSuccessfulLogin(user, command);

        // Act
        await _handler.Handle(command, CancellationToken.None);

        // Assert
        _refreshTokenRepositoryMock.Verify(
            x => x.AddAsync(
                It.Is<RefreshToken>(t =>
                    t.UserId == user.UserId &&
                    t.IpAddress == command.IpAddress),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    private static User CreateTestUser() => new()
    {
        UserId = Guid.NewGuid(),
        Username = "john.doe",
        Email = "john@example.com",
        NormalizedEmail = "JOHN@EXAMPLE.COM",
        PasswordHash = "hashed",
        PasswordSalt = "salt",
        FirstName = "John",
        LastName = "Doe",
        IsActive = true,
        IsLocked = false,
        FailedLoginAttempts = 0
    };

    private void SetupSuccessfulLogin(User user, LoginCommand command)
    {
        _userRepositoryMock.Setup(x => x.GetByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);
        _passwordHasherMock.Setup(x => x.VerifyPassword(command.Password, user.PasswordHash, user.PasswordSalt))
            .Returns(true);
        _roleRepositoryMock.Setup(x => x.GetUserRolesAsync(user.UserId, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new List<Role> { new() { RoleName = "Patient", RolePermissions = new List<RolePermission>() } });
        _jwtTokenServiceMock.Setup(x => x.GenerateAccessToken(It.IsAny<User>(), It.IsAny<IReadOnlyList<string>>(), It.IsAny<IReadOnlyList<string>>()))
            .Returns("token");
        _jwtTokenServiceMock.Setup(x => x.GenerateRefreshToken()).Returns("refresh");
        _jwtTokenServiceMock.Setup(x => x.HashToken(It.IsAny<string>())).Returns("hashed");
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>())).ReturnsAsync(1);
    }
}
