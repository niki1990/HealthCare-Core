using HealthCare.Auth.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Auth.Application.Commands.Login;

public record LoginCommand(
    string Email,
    string Password,
    string? IpAddress,
    string? DeviceInfo) : IRequest<Result<AuthResponse>>;
