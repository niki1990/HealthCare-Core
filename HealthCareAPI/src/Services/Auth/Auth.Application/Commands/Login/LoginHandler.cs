using HealthCare.Auth.Application.DTOs;
using HealthCare.Auth.Domain.Entities;
using HealthCare.Auth.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Auth.Application.Commands.Login;

public sealed class LoginHandler : IRequestHandler<LoginCommand, Result<AuthResponse>>
{
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IJwtTokenService _jwtTokenService;
    private readonly IUnitOfWork _unitOfWork;

    public LoginHandler(
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        IRefreshTokenRepository refreshTokenRepository,
        IPasswordHasher passwordHasher,
        IJwtTokenService jwtTokenService,
        IUnitOfWork unitOfWork)
    {
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _passwordHasher = passwordHasher;
        _jwtTokenService = jwtTokenService;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<AuthResponse>> Handle(LoginCommand request, CancellationToken ct)
    {
        var user = await _userRepository.GetByEmailAsync(request.Email, ct);
        if (user is null)
            return Result.Failure<AuthResponse>("Invalid email or password.");

        if (!user.IsActive)
            return Result.Failure<AuthResponse>("Account is deactivated.");

        if (user.IsLockedOut())
            return Result.Failure<AuthResponse>("Account is locked. Please try again later.");

        if (!_passwordHasher.VerifyPassword(request.Password, user.PasswordHash, user.PasswordSalt))
        {
            user.RecordFailedLogin();
            user.UpdatedDate = DateTime.UtcNow;
            user.UpdatedBy = "system";
            await _userRepository.UpdateAsync(user, ct);
            await _unitOfWork.SaveChangesAsync(ct);
            return Result.Failure<AuthResponse>("Invalid email or password.");
        }

        user.RecordLogin();

        // Get roles and permissions
        var roles = await _roleRepository.GetUserRolesAsync(user.UserId, ct);
        var roleNames = roles.Select(r => r.RoleName).ToList();
        var permissions = roles
            .SelectMany(r => r.RolePermissions)
            .Select(rp => rp.Permission.PermissionKey)
            .Distinct()
            .ToList();

        // Generate tokens
        var accessToken = _jwtTokenService.GenerateAccessToken(user, roleNames, permissions);
        var refreshTokenValue = _jwtTokenService.GenerateRefreshToken();
        var expiresAt = DateTime.UtcNow.AddMinutes(60);

        var refreshToken = new HealthCare.Auth.Domain.Entities.RefreshToken
        {
            RefreshTokenId = Guid.NewGuid(),
            UserId = user.UserId,
            TokenHash = _jwtTokenService.HashToken(refreshTokenValue),
            DeviceInfo = request.DeviceInfo,
            IpAddress = request.IpAddress,
            IssuedAt = DateTime.UtcNow,
            ExpiresAt = DateTime.UtcNow.AddDays(7),
            CreatedDate = DateTime.UtcNow,
            CreatedBy = user.UserId.ToString(),
            UpdatedDate = DateTime.UtcNow,
            UpdatedBy = user.UserId.ToString()
        };

        await _refreshTokenRepository.AddAsync(refreshToken, ct);
        user.UpdatedDate = DateTime.UtcNow;
        user.UpdatedBy = user.UserId.ToString();
        await _userRepository.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new AuthResponse(
            accessToken,
            refreshTokenValue,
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
