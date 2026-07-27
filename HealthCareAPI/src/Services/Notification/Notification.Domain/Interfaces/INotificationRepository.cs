using HealthCare.Notification.Domain.Entities;

namespace HealthCare.Notification.Domain.Interfaces;

public interface INotificationRepository
{
    Task<Entities.Notification?> GetByIdAsync(Guid notificationId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<Entities.Notification>> GetByRecipientUserIdAsync(Guid recipientUserId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<InAppNotification>> GetInAppNotificationsByUserIdAsync(Guid userId, CancellationToken cancellationToken = default);
    Task<Entities.Notification> AddAsync(Entities.Notification notification, CancellationToken cancellationToken = default);
    Task UpdateAsync(Entities.Notification notification, CancellationToken cancellationToken = default);
    Task<InAppNotification?> GetInAppNotificationByIdAsync(Guid inAppNotificationId, CancellationToken cancellationToken = default);
    Task UpdateInAppNotificationAsync(InAppNotification inAppNotification, CancellationToken cancellationToken = default);
}
