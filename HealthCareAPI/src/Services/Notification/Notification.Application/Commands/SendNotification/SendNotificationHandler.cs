using HealthCare.Notification.Application.DTOs;
using HealthCare.Notification.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Notification.Application.Commands.SendNotification;

public sealed class SendNotificationHandler : IRequestHandler<SendNotificationCommand, Result<SendNotificationDto>>
{
    private readonly INotificationRepository _notificationRepository;
    private readonly IUnitOfWork _unitOfWork;

    public SendNotificationHandler(
        INotificationRepository notificationRepository,
        IUnitOfWork unitOfWork)
    {
        _notificationRepository = notificationRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<SendNotificationDto>> Handle(SendNotificationCommand request, CancellationToken ct)
    {
        var notification = new Domain.Entities.Notification
        {
            NotificationId = Guid.NewGuid(),
            NotificationNumber = GenerateNotificationNumber(),
            RecipientUserId = request.RecipientUserId,
            RecipientEmail = request.RecipientEmail,
            RecipientPhone = request.RecipientPhone,
            RecipientDeviceToken = request.RecipientDeviceToken,
            NotificationEventTypeId = request.NotificationEventTypeId,
            NotificationChannelId = request.NotificationChannelId,
            NotificationTemplateId = request.NotificationTemplateId,
            Subject = request.Subject,
            Body = request.Body,
            RelatedEntityType = request.RelatedEntityType,
            RelatedEntityId = request.RelatedEntityId,
            ScheduledAt = DateTime.UtcNow,
            Priority = request.Priority,
            Status = "Pending",
            RetryCount = 0,
            MaxRetries = request.MaxRetries,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = request.RecipientUserId.ToString()
        };

        await _notificationRepository.AddAsync(notification, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success(new SendNotificationDto(
            notification.NotificationId,
            notification.NotificationNumber,
            notification.Status));
    }

    private static string GenerateNotificationNumber()
    {
        return $"NTF-{DateTime.UtcNow:yyyyMMdd}-{Guid.NewGuid().ToString("N")[..8].ToUpperInvariant()}";
    }
}
