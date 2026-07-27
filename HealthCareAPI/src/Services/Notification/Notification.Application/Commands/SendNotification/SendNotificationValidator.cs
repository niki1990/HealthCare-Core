using FluentValidation;

namespace HealthCare.Notification.Application.Commands.SendNotification;

public sealed class SendNotificationValidator : AbstractValidator<SendNotificationCommand>
{
    public SendNotificationValidator()
    {
        RuleFor(x => x.RecipientUserId)
            .NotEmpty().WithMessage("RecipientUserId is required");

        RuleFor(x => x.NotificationEventTypeId)
            .NotEmpty().WithMessage("NotificationEventTypeId is required");

        RuleFor(x => x.NotificationChannelId)
            .NotEmpty().WithMessage("NotificationChannelId is required");

        RuleFor(x => x.Body)
            .NotEmpty().WithMessage("Body is required");

        RuleFor(x => x.Priority)
            .InclusiveBetween((byte)1, (byte)5).WithMessage("Priority must be between 1 and 5");

        RuleFor(x => x.MaxRetries)
            .GreaterThanOrEqualTo(0).WithMessage("MaxRetries must be 0 or greater");

        RuleFor(x => x.RecipientEmail)
            .EmailAddress().When(x => !string.IsNullOrEmpty(x.RecipientEmail))
            .WithMessage("A valid email address is required");
    }
}
