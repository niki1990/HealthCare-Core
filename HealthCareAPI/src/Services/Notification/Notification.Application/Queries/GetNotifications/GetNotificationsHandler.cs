using HealthCare.Notification.Application.DTOs;
using HealthCare.Notification.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Queries.GetNotifications;

public sealed class GetNotificationsHandler : IRequestHandler<GetNotificationsQuery, Result<IReadOnlyList<NotificationDto>>>
{
    private readonly INotificationRepository _notificationRepository;

    public GetNotificationsHandler(INotificationRepository notificationRepository)
    {
        _notificationRepository = notificationRepository;
    }

    public async Task<Result<IReadOnlyList<NotificationDto>>> Handle(GetNotificationsQuery request, CancellationToken ct)
    {
        var notifications = await _notificationRepository.GetByRecipientUserIdAsync(request.RecipientUserId, ct);

        var dtos = notifications.Select(n => new NotificationDto(
            n.NotificationId,
            n.NotificationNumber,
            n.RecipientUserId,
            n.RecipientEmail,
            n.RecipientPhone,
            n.Subject,
            n.Body,
            n.RelatedEntityType,
            n.RelatedEntityId,
            n.ScheduledAt,
            n.SentAt,
            n.ExpiresAt,
            n.Priority,
            n.Status,
            n.RetryCount,
            n.MaxRetries,
            n.LastError,
            n.CreatedDate)).ToList();

        return Result.Success<IReadOnlyList<NotificationDto>>(dtos);
    }
}
