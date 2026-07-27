using FluentValidation;

namespace HealthCare.Doctor.Application.Commands.CreateDoctor;

public sealed class CreateDoctorValidator : AbstractValidator<CreateDoctorCommand>
{
    public CreateDoctorValidator()
    {
        RuleFor(x => x.UserId)
            .NotEmpty().WithMessage("User ID is required.");

        RuleFor(x => x.DoctorNumber)
            .NotEmpty().WithMessage("Doctor number is required.")
            .MaximumLength(20).WithMessage("Doctor number must not exceed 20 characters.");

        RuleFor(x => x.FirstName)
            .NotEmpty().WithMessage("First name is required.")
            .MaximumLength(100).WithMessage("First name must not exceed 100 characters.");

        RuleFor(x => x.MiddleName)
            .MaximumLength(100).WithMessage("Middle name must not exceed 100 characters.");

        RuleFor(x => x.LastName)
            .NotEmpty().WithMessage("Last name is required.")
            .MaximumLength(100).WithMessage("Last name must not exceed 100 characters.");

        RuleFor(x => x.Title)
            .MaximumLength(50).WithMessage("Title must not exceed 50 characters.");

        RuleFor(x => x.Suffix)
            .MaximumLength(50).WithMessage("Suffix must not exceed 50 characters.");

        RuleFor(x => x.DepartmentId)
            .NotEmpty().WithMessage("Department is required.");

        RuleFor(x => x.PrimarySpecialtyId)
            .NotEmpty().WithMessage("Primary specialty is required.");

        RuleFor(x => x.LicenseNumber)
            .NotEmpty().WithMessage("License number is required.")
            .MaximumLength(100).WithMessage("License number must not exceed 100 characters.");

        RuleFor(x => x.LicenseState)
            .MaximumLength(100).WithMessage("License state must not exceed 100 characters.");

        RuleFor(x => x.LicenseExpiryDate)
            .NotEmpty().WithMessage("License expiry date is required.");

        RuleFor(x => x.NpiNumber)
            .MaximumLength(20).WithMessage("NPI number must not exceed 20 characters.");

        RuleFor(x => x.DeaNumber)
            .MaximumLength(20).WithMessage("DEA number must not exceed 20 characters.");

        RuleFor(x => x.GenderCode)
            .MaximumLength(10).WithMessage("Gender code must not exceed 10 characters.");

        RuleFor(x => x.PrimaryPhone)
            .NotEmpty().WithMessage("Primary phone is required.")
            .MaximumLength(20).WithMessage("Primary phone must not exceed 20 characters.");

        RuleFor(x => x.SecondaryPhone)
            .MaximumLength(20).WithMessage("Secondary phone must not exceed 20 characters.");

        RuleFor(x => x.Email)
            .NotEmpty().WithMessage("Email is required.")
            .EmailAddress().WithMessage("A valid email address is required.")
            .MaximumLength(320).WithMessage("Email must not exceed 320 characters.");

        RuleFor(x => x.ProfilePhotoUrl)
            .MaximumLength(1000).WithMessage("Profile photo URL must not exceed 1000 characters.");

        RuleFor(x => x.ConsultationFee)
            .GreaterThanOrEqualTo(0).WithMessage("Consultation fee cannot be negative.");

        RuleFor(x => x.FollowUpFee)
            .GreaterThanOrEqualTo(0).WithMessage("Follow-up fee cannot be negative.");

        RuleFor(x => x.JoinDate)
            .NotEmpty().WithMessage("Join date is required.");
    }
}
