using System.Net;
using System.Net.Http.Json;
using HealthCare.Auth.Application.Commands.RegisterUser;
using HealthCare.Auth.Application.DTOs;

namespace HealthCare.Auth.IntegrationTests.Controllers;

/// <summary>
/// Integration tests for AuthController - demonstrates:
/// 1. WebApplicationFactory usage for real HTTP testing
/// 2. Testing full request pipeline (middleware, routing, DI, DB)
/// 3. HttpClient with JSON serialization
/// 4. Testing HTTP status codes and response bodies
/// 5. IClassFixture for shared test context
/// </summary>
public class AuthControllerTests : IClassFixture<CustomWebApplicationFactory>
{
    private readonly HttpClient _client;

    public AuthControllerTests(CustomWebApplicationFactory factory)
    {
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task Register_WithValidData_Returns201Created()
    {
        // Arrange
        var command = new RegisterUserCommand(
            Username: $"testuser_{Guid.NewGuid():N}",
            Email: $"test_{Guid.NewGuid():N}@example.com",
            Password: "Str0ng!P@ssword",
            FirstName: "Test",
            LastName: "User",
            PhoneNumber: "+1234567890");

        // Act
        var response = await _client.PostAsJsonAsync("/api/Auth/register", command);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.Created);

        var result = await response.Content.ReadFromJsonAsync<RegisterResponse>();
        result.Should().NotBeNull();
        result!.Email.Should().Be(command.Email);
        result.UserId.Should().NotBeEmpty();
    }

    [Fact]
    public async Task Register_WithDuplicateEmail_Returns400BadRequest()
    {
        // Arrange - Register first user
        var email = $"duplicate_{Guid.NewGuid():N}@example.com";
        var command1 = new RegisterUserCommand(
            $"user1_{Guid.NewGuid():N}", email, "Str0ng!P@ss1",
            "First", "User", null);
        await _client.PostAsJsonAsync("/api/Auth/register", command1);

        // Act - Try same email again
        var command2 = new RegisterUserCommand(
            $"user2_{Guid.NewGuid():N}", email, "Str0ng!P@ss2",
            "Second", "User", null);
        var response = await _client.PostAsJsonAsync("/api/Auth/register", command2);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Login_WithValidCredentials_ReturnsTokens()
    {
        // Arrange - Register a user first
        var email = $"login_{Guid.NewGuid():N}@example.com";
        var password = "Str0ng!P@ssword";
        var registerCmd = new RegisterUserCommand(
            $"loginuser_{Guid.NewGuid():N}", email, password,
            "Login", "Test", null);
        await _client.PostAsJsonAsync("/api/Auth/register", registerCmd);

        // Act - Login
        var loginRequest = new { Email = email, Password = password };
        var response = await _client.PostAsJsonAsync("/api/Auth/login", loginRequest);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.OK);

        var result = await response.Content.ReadFromJsonAsync<AuthResponse>();
        result.Should().NotBeNull();
        result!.AccessToken.Should().NotBeNullOrEmpty();
        result.RefreshToken.Should().NotBeNullOrEmpty();
        result.User.Should().NotBeNull();
        result.User.Email.Should().Be(email);
        result.User.Roles.Should().Contain("Patient");
    }

    [Fact]
    public async Task Login_WithWrongPassword_Returns401Unauthorized()
    {
        // Arrange
        var email = $"wrongpass_{Guid.NewGuid():N}@example.com";
        var registerCmd = new RegisterUserCommand(
            $"wpuser_{Guid.NewGuid():N}", email, "Correct!Pass1",
            "Wrong", "Pass", null);
        await _client.PostAsJsonAsync("/api/Auth/register", registerCmd);

        // Act
        var loginRequest = new { Email = email, Password = "WrongPassword!" };
        var response = await _client.PostAsJsonAsync("/api/Auth/login", loginRequest);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task Login_WithNonExistentEmail_Returns401Unauthorized()
    {
        // Act
        var loginRequest = new { Email = "nonexistent@example.com", Password = "AnyPass1!" };
        var response = await _client.PostAsJsonAsync("/api/Auth/login", loginRequest);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task RefreshToken_WithValidToken_ReturnsNewTokens()
    {
        // Arrange - Register and login to get tokens
        var email = $"refresh_{Guid.NewGuid():N}@example.com";
        var password = "Str0ng!P@ssword";
        await _client.PostAsJsonAsync("/api/Auth/register", new RegisterUserCommand(
            $"refreshuser_{Guid.NewGuid():N}", email, password, "Refresh", "Test", null));

        var loginResponse = await _client.PostAsJsonAsync("/api/Auth/login",
            new { Email = email, Password = password });
        var authResult = await loginResponse.Content.ReadFromJsonAsync<AuthResponse>();

        // Act - Use refresh token
        var refreshRequest = new { RefreshToken = authResult!.RefreshToken };
        var response = await _client.PostAsJsonAsync("/api/Auth/refresh-token", refreshRequest);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.OK);
        var newTokens = await response.Content.ReadFromJsonAsync<AuthResponse>();
        newTokens.Should().NotBeNull();
        newTokens!.AccessToken.Should().NotBeNullOrEmpty();
        newTokens.AccessToken.Should().NotBe(authResult.AccessToken);
    }
}
