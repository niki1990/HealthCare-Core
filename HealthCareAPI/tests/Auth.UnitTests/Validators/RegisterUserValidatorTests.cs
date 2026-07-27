using HealthCare.Auth.Application.Commands.RegisterUser;

namespace HealthCare.Auth.UnitTests.Validators;

/// <summary>
/// Unit tests for FluentValidation validators - demonstrates:
/// 1. Testing validation rules independently
/// 2. Theory + InlineData for parameterized tests
/// 3. Testing edge cases (boundary values)
/// </summary>
public class RegisterUserValidatorTests
{
    private readonly RegisterUserValidator _validator;

    public RegisterUserValidatorTests()
    {
        _validator = new RegisterUserValidator();
    }

    [Fact]
    public void Validate_WithValidCommand_ShouldPass()
    {
        // Arrange
        var command = new RegisterUserCommand(
            "johndoe", "john@example.com", "Str0ng!Pass",
            "John", "Doe", "+1234567890");

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.IsValid.Should().BeTrue();
        result.Errors.Should().BeEmpty();
    }

    [Theory]
    [InlineData("")]
    [InlineData("  ")]
    [InlineData(null)]
    public void Validate_WithEmptyEmail_ShouldFail(string? email)
    {
        // Arrange
        var command = new RegisterUserCommand(
            "johndoe", email!, "Str0ng!Pass", "John", "Doe", null);

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Email");
    }

    [Theory]
    [InlineData("notanemail")]
    [InlineData("missing@")]
    [InlineData("@nodomain")]
    public void Validate_WithInvalidEmail_ShouldFail(string email)
    {
        // Arrange
        var command = new RegisterUserCommand(
            "johndoe", email, "Str0ng!Pass", "John", "Doe", null);

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Email");
    }

    [Theory]
    [InlineData("short")]         // No uppercase, no digit, no special char
    [InlineData("ALLCAPS1!")]     // No lowercase
    [InlineData("nouppercase1!")] // No uppercase
    [InlineData("NoDigit!here")]  // No digit
    [InlineData("NoSpecial1")]    // No special character
    [InlineData("Ab1!")]          // Too short (< 8 chars)
    public void Validate_WithWeakPassword_ShouldFail(string password)
    {
        // Arrange
        var command = new RegisterUserCommand(
            "johndoe", "john@example.com", password, "John", "Doe", null);

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Password");
    }

    [Theory]
    [InlineData("Str0ng!Pass")]
    [InlineData("C0mpl3x@Password")]
    [InlineData("MyP@ssw0rd!123")]
    public void Validate_WithStrongPassword_ShouldPass(string password)
    {
        // Arrange
        var command = new RegisterUserCommand(
            "johndoe", "john@example.com", password, "John", "Doe", null);

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.Errors.Should().NotContain(e => e.PropertyName == "Password");
    }

    [Theory]
    [InlineData("ab")]   // Too short (< 3)
    [InlineData("")]
    public void Validate_WithShortUsername_ShouldFail(string username)
    {
        // Arrange
        var command = new RegisterUserCommand(
            username, "john@example.com", "Str0ng!Pass", "John", "Doe", null);

        // Act
        var result = _validator.Validate(command);

        // Assert
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Username");
    }

    [Fact]
    public void Validate_WithMissingFirstName_ShouldFail()
    {
        var command = new RegisterUserCommand(
            "johndoe", "john@example.com", "Str0ng!Pass", "", "Doe", null);

        var result = _validator.Validate(command);

        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "FirstName");
    }

    [Fact]
    public void Validate_WithMissingLastName_ShouldFail()
    {
        var command = new RegisterUserCommand(
            "johndoe", "john@example.com", "Str0ng!Pass", "John", "", null);

        var result = _validator.Validate(command);

        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "LastName");
    }
}
