using HealthCare.Notification.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Notification.Infrastructure.Persistence;

public class NotificationDbContext : DbContext
{
    public NotificationDbContext(DbContextOptions<NotificationDbContext> options) : base(options) { }

    public DbSet<Domain.Entities.Notification> Notifications => Set<Domain.Entities.Notification>();
    public DbSet<NotificationChannel> NotificationChannels => Set<NotificationChannel>();
    public DbSet<NotificationEventType> NotificationEventTypes => Set<NotificationEventType>();
    public DbSet<NotificationTemplate> NotificationTemplates => Set<NotificationTemplate>();
    public DbSet<NotificationDeliveryLog> NotificationDeliveryLogs => Set<NotificationDeliveryLog>();
    public DbSet<InAppNotification> InAppNotifications => Set<InAppNotification>();
    public DbSet<UserNotificationPreference> UserNotificationPreferences => Set<UserNotificationPreference>();
    public DbSet<NotificationOptOut> NotificationOptOuts => Set<NotificationOptOut>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(NotificationDbContext).Assembly);

        // Map to singular table names matching the database schema
        modelBuilder.Entity<Domain.Entities.Notification>().ToTable("Notification");
        modelBuilder.Entity<NotificationChannel>().ToTable("NotificationChannel");
        modelBuilder.Entity<NotificationEventType>().ToTable("NotificationEventType");
        modelBuilder.Entity<NotificationTemplate>().ToTable("NotificationTemplate");
        modelBuilder.Entity<NotificationDeliveryLog>().ToTable("NotificationDeliveryLog");
        modelBuilder.Entity<InAppNotification>().ToTable("InAppNotification");
        modelBuilder.Entity<UserNotificationPreference>().ToTable("UserNotificationPreference");
        modelBuilder.Entity<NotificationOptOut>().ToTable("NotificationOptOut");

        // Ignore BaseEntity.Id property - tables use their own primary keys
        foreach (var entityType in modelBuilder.Model.GetEntityTypes())
        {
            var idProperty = entityType.FindProperty("Id");
            if (idProperty != null && entityType.FindProperty(entityType.ClrType.Name + "Id") != null)
            {
                modelBuilder.Entity(entityType.ClrType).Ignore("Id");
            }
        }

        base.OnModelCreating(modelBuilder);
    }
}
