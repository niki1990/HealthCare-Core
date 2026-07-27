using HealthCare.Auth.Application.DTOs;
using HealthCare.Auth.Domain.Entities;
using HealthCare.Auth.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Auth.Application.Commands.RegisterUser;

public sealed class RegisterUserHandler : IRequestHandler<RegisterUserCommand, Result<RegisterResponse>>
{
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly IUnitOfWork _unitOfWork;

    public RegisterUserHandler(
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        IPasswordHasher passwordHasher,
        IUnitOfWork unitOfWork)
    {
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _passwordHasher = passwordHasher;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<RegisterResponse>> Handle(RegisterUserCommand request, CancellationToken ct)
    {
        if (await _userRepository.ExistsByEmailAsync(request.Email, ct))
            return Result.Failure<RegisterResponse>("A user with this email already exists.");

        if (await _userRepository.ExistsByUsernameAsync(request.Username, ct))
            return Result.Failure<RegisterResponse>("A user with this username already exists.");

        var (hash, salt) = _passwordHasher.HashPassword(request.Password);

        var user = new User
        {
            UserId = Guid.NewGuid(),
            Username = request.Username,
            Email = request.Email,
            NormalizedEmail = request.Email.ToUpperInvariant(),
            PasswordHash = hash,
            PasswordSalt = salt,
            FirstName = request.FirstName,
            LastName = request.LastName,
            PhoneNumber = request.PhoneNumber,
            IsActive = true,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "system",
            UpdatedDate = DateTime.UtcNow,
            UpdatedBy = "system"
        };

        // Assign default "Patient" role
        var patientRole = await _roleRepository.GetByNameAsync("Patient", ct);
        if (patientRole is not null)
        {
            user.UserRoles.Add(new UserRole
            {
                UserRoleId = Guid.NewGuid(),
                UserId = user.UserId,
                RoleId = patientRole.RoleId,
                AssignedDate = DateTime.UtcNow,
                CreatedDate = DateTime.UtcNow,
                CreatedBy = "system",
                UpdatedDate = DateTime.UtcNow,
                UpdatedBy = "system"
            });
        }

        await _userRepository.AddAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new RegisterResponse(
            user.UserId,
            user.Email,
            "Registration successful. Please verify your email."));
    }
}
