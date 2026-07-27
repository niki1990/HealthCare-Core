using HealthCare.Notification.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Notification.Application.Commands.SendNotification;

public record SendNotificationCommand(
    Guid RecipientUserId,
    string? RecipientEmail,
    string? RecipientPhone,
    string? RecipientDeviceToken,
    Guid NotificationEventTypeId,
    Guid NotificationChannelId,
    Guid? NotificationTemplateId,
    string? Subject,
    string Body,
    string? RelatedEntityType,
    Guid? RelatedEntityId,
    byte Priority,
    int MaxRetries) : IRequest<Result<SendNotificationDto>>;
