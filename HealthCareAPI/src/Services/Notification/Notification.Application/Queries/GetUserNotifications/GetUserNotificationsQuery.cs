using HealthCare.Notification.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Queries.GetUserNotifications;

public record GetUserNotificationsQuery(Guid UserId) : IRequest<Result<IReadOnlyList<InAppNotificationDto>>>;
