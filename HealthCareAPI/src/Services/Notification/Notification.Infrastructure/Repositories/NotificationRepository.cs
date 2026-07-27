using HealthCare.Notification.Domain.Entities;
using HealthCare.Notification.Domain.Interfaces;
using HealthCare.Notification.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Notification.Infrastructure.Repositories;

public sealed class NotificationRepository : INotificationRepository
{
    private readonly NotificationDbContext _context;

    public NotificationRepository(NotificationDbContext context)
    {
        _context = context;
    }

    public async Task<Domain.Entities.Notification?> GetByIdAsync(Guid notificationId, CancellationToken cancellationToken = default)
    {
        return await _context.Notifications
            .Include(n => n.NotificationEventType)
            .Include(n => n.NotificationChannel)
            .Include(n => n.DeliveryLogs)
            .FirstOrDefaultAsync(n => n.NotificationId == notificationId, cancellationToken);
    }

    public async Task<IReadOnlyList<Domain.Entities.Notification>> GetByRecipientUserIdAsync(Guid recipientUserId, CancellationToken cancellationToken = default)
    {
        return await _context.Notifications
            .Include(n => n.NotificationEventType)
            .Include(n => n.NotificationChannel)
            .Where(n => n.RecipientUserId == recipientUserId)
            .OrderByDescending(n => n.CreatedDate)
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<InAppNotification>> GetInAppNotificationsByUserIdAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        return await _context.InAppNotifications
            .Where(n => n.RecipientUserId == userId)
            .OrderByDescending(n => n.CreatedDate)
            .ToListAsync(cancellationToken);
    }

    public async Task<Domain.Entities.Notification> AddAsync(Domain.Entities.Notification notification, CancellationToken cancellationToken = default)
    {
        await _context.Notifications.AddAsync(notification, cancellationToken);
        return notification;
    }

    public Task UpdateAsync(Domain.Entities.Notification notification, CancellationToken cancellationToken = default)
    {
        _context.Notifications.Update(notification);
        return Task.CompletedTask;
    }

    public async Task<InAppNotification?> GetInAppNotificationByIdAsync(Guid inAppNotificationId, CancellationToken cancellationToken = default)
    {
        return await _context.InAppNotifications
            .FirstOrDefaultAsync(n => n.InAppNotificationId == inAppNotificationId, cancellationToken);
    }

    public Task UpdateInAppNotificationAsync(InAppNotification inAppNotification, CancellationToken cancellationToken = default)
    {
        _context.InAppNotifications.Update(inAppNotification);
        return Task.CompletedTask;
    }
}
