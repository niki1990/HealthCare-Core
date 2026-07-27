using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Commands.SendNotification;

public record MarkNotificationReadCommand(Guid InAppNotificationId) : IRequest<Result>;
