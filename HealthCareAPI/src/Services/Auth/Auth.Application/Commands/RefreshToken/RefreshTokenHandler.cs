using HealthCare.Auth.Application.DTOs;
using HealthCare.Auth.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Auth.Application.Commands.RefreshToken;

public sealed class RefreshTokenHandler : IRequestHandler<RefreshTokenCommand, Result<AuthResponse>>
{
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IJwtTokenService _jwtTokenService;
    private readonly IUnitOfWork _unitOfWork;

    public RefreshTokenHandler(
        IRefreshTokenRepository refreshTokenRepository,
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        IJwtTokenService jwtTokenService,
        IUnitOfWork unitOfWork)
    {
        _refreshTokenRepository = refreshTokenRepository;
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _jwtTokenService = jwtTokenService;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<AuthResponse>> Handle(RefreshTokenCommand request, CancellationToken ct)
    {
        var tokenHash = _jwtTokenService.HashToken(request.RefreshToken);
        var existingToken = await _refreshTokenRepository.GetByTokenHashAsync(tokenHash, ct);

        if (existingToken is null || !existingToken.IsActive)
            return Result.Failure<AuthResponse>("Invalid or expired refresh token.");

        var user = await _userRepository.GetByIdAsync(existingToken.UserId, ct);
        if (user is null || !user.IsActive)
            return Result.Failure<AuthResponse>("User not found or deactivated.");

        // Revoke old token
        existingToken.IsRevoked = true;
        existingToken.RevokedAt = DateTime.UtcNow;

        // Generate new tokens
        var roles = await _roleRepository.GetUserRolesAsync(user.UserId, ct);
        var roleNames = roles.Select(r => r.RoleName).ToList();
        var permissions = roles
            .SelectMany(r => r.RolePermissions)
            .Select(rp => rp.Permission.PermissionKey)
            .Distinct()
            .ToList();

        var newAccessToken = _jwtTokenService.GenerateAccessToken(user, roleNames, permissions);
        var newRefreshTokenValue = _jwtTokenService.GenerateRefreshToken();
        var expiresAt = DateTime.UtcNow.AddMinutes(60);

        var newRefreshToken = new Domain.Entities.RefreshToken
        {
            RefreshTokenId = Guid.NewGuid(),
            UserId = user.UserId,
            TokenHash = _jwtTokenService.HashToken(newRefreshTokenValue),
            IpAddress = request.IpAddress,
            IssuedAt = DateTime.UtcNow,
            ExpiresAt = DateTime.UtcNow.AddDays(7),
            CreatedDate = DateTime.UtcNow,
            CreatedBy = user.UserId.ToString()
        };

        existingToken.ReplacedByTokenHash = newRefreshToken.TokenHash;

        await _refreshTokenRepository.UpdateAsync(existingToken, ct);
        await _refreshTokenRepository.AddAsync(newRefreshToken, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new AuthResponse(
            newAccessToken,
            newRefreshTokenValue,
            expiresAt,
            new UserDto(
                user.UserId,
                user.Username,
                user.Email,
                user.FirstName,
                user.LastName,
                roleNames,
                permissions)));
    }
}
