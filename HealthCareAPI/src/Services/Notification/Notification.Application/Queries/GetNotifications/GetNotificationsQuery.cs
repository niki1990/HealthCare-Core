using HealthCare.Notification.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Queries.GetNotifications;

public record GetNotificationsQuery(Guid RecipientUserId) : IRequest<Result<IReadOnlyList<NotificationDto>>>;
