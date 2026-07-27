using HealthCare.Notification.Application.DTOs;
using HealthCare.Notification.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Queries.GetUserNotifications;

public sealed class GetUserNotificationsHandler : IRequestHandler<GetUserNotificationsQuery, Result<IReadOnlyList<InAppNotificationDto>>>
{
    private readonly INotificationRepository _notificationRepository;

    public GetUserNotificationsHandler(INotificationRepository notificationRepository)
    {
        _notificationRepository = notificationRepository;
    }

    public async Task<Result<IReadOnlyList<InAppNotificationDto>>> Handle(GetUserNotificationsQuery request, CancellationToken ct)
    {
        var notifications = await _notificationRepository.GetInAppNotificationsByUserIdAsync(request.UserId, ct);

        var dtos = notifications.Select(n => new InAppNotificationDto(
            n.InAppNotificationId,
            n.NotificationId,
            n.Title,
            n.Message,
            n.ActionUrl,
            n.IconType,
            n.IsRead,
            n.ReadAt,
            n.ExpiresAt,
            n.CreatedDate)).ToList();

        return Result.Success<IReadOnlyList<InAppNotificationDto>>(dtos);
    }
}
