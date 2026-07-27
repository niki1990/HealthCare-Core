using HealthCare.Auth.Application.Commands.RegisterUser;
using HealthCare.Auth.Application.DTOs;
using HealthCare.Auth.Domain.Entities;
using HealthCare.Auth.Domain.Interfaces;
using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.UnitTests.Handlers;

/// <summary>
/// Unit tests for RegisterUserHandler - demonstrates:
/// 1. Moq setup with It.IsAny, It.Is
/// 2. Verifying repository calls
/// 3. Testing success/failure paths
/// 4. Arrange-Act-Assert pattern
/// </summary>
public class RegisterUserHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly Mock<IRoleRepository> _roleRepositoryMock;
    private readonly Mock<IPasswordHasher> _passwordHasherMock;
    private readonly Mock<IUnitOfWork> _unitOfWorkMock;
    private readonly RegisterUserHandler _handler;

    public RegisterUserHandlerTests()
    {
        _userRepositoryMock = new Mock<IUserRepository>();
        _roleRepositoryMock = new Mock<IRoleRepository>();
        _passwordHasherMock = new Mock<IPasswordHasher>();
        _unitOfWorkMock = new Mock<IUnitOfWork>();

        _handler = new RegisterUserHandler(
            _userRepositoryMock.Object,
            _roleRepositoryMock.Object,
            _passwordHasherMock.Object,
            _unitOfWorkMock.Object);
    }

    [Fact]
    public async Task Handle_WithValidCommand_ReturnsSuccessResult()
    {
        // Arrange
        var command = CreateValidCommand();

        _userRepositoryMock.Setup(x => x.ExistsByEmailAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _userRepositoryMock.Setup(x => x.ExistsByUsernameAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _passwordHasherMock.Setup(x => x.HashPassword(It.IsAny<string>()))
            .Returns(("hashedPassword", "salt123"));
        _roleRepositoryMock.Setup(x => x.GetByNameAsync("Patient", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new Role { RoleId = Guid.NewGuid(), RoleName = "Patient" });
        _userRepositoryMock.Setup(x => x.AddAsync(It.IsAny<User>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((User u, CancellationToken _) => u);
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsSuccess.Should().BeTrue();
        result.Value.Should().NotBeNull();
        result.Value.Email.Should().Be(command.Email);
        result.Value.Message.Should().Contain("successful");
    }

    [Fact]
    public async Task Handle_WithDuplicateEmail_ReturnsFailure()
    {
        // Arrange
        var command = CreateValidCommand();

        _userRepositoryMock.Setup(x => x.ExistsByEmailAsync(command.Email, It.IsAny<CancellationToken>()))
            .ReturnsAsync(true); // Email already exists

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        result.Errors.Should().Contain(e => e.Contains("email already exists"));
    }

    [Fact]
    public async Task Handle_WithDuplicateUsername_ReturnsFailure()
    {
        // Arrange
        var command = CreateValidCommand();

        _userRepositoryMock.Setup(x => x.ExistsByEmailAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _userRepositoryMock.Setup(x => x.ExistsByUsernameAsync(command.Username, It.IsAny<CancellationToken>()))
            .ReturnsAsync(true); // Username taken

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        result.IsFailure.Should().BeTrue();
        result.Errors.Should().Contain(e => e.Contains("username already exists"));
    }

    [Fact]
    public async Task Handle_WhenSuccessful_CallsPasswordHasher()
    {
        // Arrange
        var command = CreateValidCommand();
        SetupSuccessfulRegistration();

        // Act
        await _handler.Handle(command, CancellationToken.None);

        // Assert - Verify interactions
        _passwordHasherMock.Verify(
            x => x.HashPassword(command.Password),
            Times.Once,
            "Password should be hashed exactly once");
    }

    [Fact]
    public async Task Handle_WhenSuccessful_SavesChanges()
    {
        // Arrange
        var command = CreateValidCommand();
        SetupSuccessfulRegistration();

        // Act
        await _handler.Handle(command, CancellationToken.None);

        // Assert
        _unitOfWorkMock.Verify(
            x => x.SaveChangesAsync(It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task Handle_WhenSuccessful_AssignsPatientRole()
    {
        // Arrange
        var command = CreateValidCommand();
        var patientRole = new Role { RoleId = Guid.NewGuid(), RoleName = "Patient" };

        _userRepositoryMock.Setup(x => x.ExistsByEmailAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _userRepositoryMock.Setup(x => x.ExistsByUsernameAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _passwordHasherMock.Setup(x => x.HashPassword(It.IsAny<string>()))
            .Returns(("hash", "salt"));
        _roleRepositoryMock.Setup(x => x.GetByNameAsync("Patient", It.IsAny<CancellationToken>()))
            .ReturnsAsync(patientRole);
        _userRepositoryMock.Setup(x => x.AddAsync(It.IsAny<User>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((User u, CancellationToken _) => u);
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);

        // Act
        await _handler.Handle(command, CancellationToken.None);

        // Assert - Verify user was added with a role
        _userRepositoryMock.Verify(
            x => x.AddAsync(
                It.Is<User>(u => u.UserRoles.Any(ur => ur.RoleId == patientRole.RoleId)),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    private static RegisterUserCommand CreateValidCommand() => new(
        Username: "john.doe",
        Email: "john@example.com",
        Password: "SecureP@ss123!",
        FirstName: "John",
        LastName: "Doe",
        PhoneNumber: "+1234567890");

    private void SetupSuccessfulRegistration()
    {
        _userRepositoryMock.Setup(x => x.ExistsByEmailAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _userRepositoryMock.Setup(x => x.ExistsByUsernameAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _passwordHasherMock.Setup(x => x.HashPassword(It.IsAny<string>()))
            .Returns(("hash", "salt"));
        _roleRepositoryMock.Setup(x => x.GetByNameAsync("Patient", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new Role { RoleId = Guid.NewGuid(), RoleName = "Patient" });
        _userRepositoryMock.Setup(x => x.AddAsync(It.IsAny<User>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((User u, CancellationToken _) => u);
        _unitOfWorkMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);
    }
}
