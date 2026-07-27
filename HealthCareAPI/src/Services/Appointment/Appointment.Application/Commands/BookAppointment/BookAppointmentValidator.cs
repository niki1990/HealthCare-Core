using FluentValidation;

namespace HealthCare.Appointment.Application.Commands.BookAppointment;

public sealed class BookAppointmentValidator : AbstractValidator<BookAppointmentCommand>
{
    public BookAppointmentValidator()
    {
        RuleFor(x => x.PatientId)
            .NotEmpty().WithMessage("Patient ID is required.");

        RuleFor(x => x.DoctorId)
            .NotEmpty().WithMessage("Doctor ID is required.");

        RuleFor(x => x.AppointmentTypeId)
            .NotEmpty().WithMessage("Appointment type is required.");

        RuleFor(x => x.AppointmentStatusId)
            .NotEmpty().WithMessage("Appointment status is required.");

        RuleFor(x => x.AppointmentDate)
            .NotEmpty().WithMessage("Appointment date is required.");

        RuleFor(x => x.StartTime)
            .NotEmpty().WithMessage("Start time is required.");

        RuleFor(x => x.EndTime)
            .NotEmpty().WithMessage("End time is required.")
            .GreaterThan(x => x.StartTime).WithMessage("End time must be after start time.");

        RuleFor(x => x.DurationMinutes)
            .GreaterThan(0).WithMessage("Duration must be greater than zero.")
            .LessThanOrEqualTo(480).WithMessage("Duration must not exceed 480 minutes.");

        RuleFor(x => x.ChiefComplaint)
            .MaximumLength(1000).WithMessage("Chief complaint must not exceed 1000 characters.");

        RuleFor(x => x.RoomNumber)
            .MaximumLength(50).WithMessage("Room number must not exceed 50 characters.");

        RuleFor(x => x.TelemedicineUrl)
            .MaximumLength(1000).WithMessage("Telemedicine URL must not exceed 1000 characters.");

        RuleFor(x => x.PatientNotes)
            .MaximumLength(2000).WithMessage("Patient notes must not exceed 2000 characters.");

        RuleFor(x => x.InternalNotes)
            .MaximumLength(2000).WithMessage("Internal notes must not exceed 2000 characters.");
    }
}
