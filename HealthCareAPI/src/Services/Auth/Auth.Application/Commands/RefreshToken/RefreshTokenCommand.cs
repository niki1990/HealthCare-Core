using HealthCare.Auth.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Auth.Application.Commands.RefreshToken;

public record RefreshTokenCommand(
    string RefreshToken,
    string? IpAddress) : IRequest<Result<AuthResponse>>;
