using HealthCare.Notification.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Notification.Infrastructure.Configurations;

public class NotificationConfiguration : IEntityTypeConfiguration<Domain.Entities.Notification>
{
    public void Configure(EntityTypeBuilder<Domain.Entities.Notification> builder)
    {
        builder.ToTable("Notification");

        builder.HasKey(n => n.NotificationId);
        builder.Ignore(n => n.Id);
        builder.Ignore(n => n.DomainEvents);

        builder.Property(n => n.NotificationNumber).HasMaxLength(30).IsRequired();
        builder.Property(n => n.RecipientEmail).HasMaxLength(320);
        builder.Property(n => n.RecipientPhone).HasMaxLength(20);
        builder.Property(n => n.RecipientDeviceToken).HasMaxLength(512);
        builder.Property(n => n.Subject).HasMaxLength(500);
        builder.Property(n => n.Body).IsRequired();
        builder.Property(n => n.RelatedEntityType).HasMaxLength(50);
        builder.Property(n => n.ScheduledAt).HasColumnType("datetime2");
        builder.Property(n => n.SentAt).HasColumnType("datetime2");
        builder.Property(n => n.ExpiresAt).HasColumnType("datetime2");
        builder.Property(n => n.Status).HasMaxLength(20).IsRequired();
        builder.Property(n => n.LastError).HasMaxLength(2000);

        // Audit fields
        builder.Property(n => n.CreatedDate).HasColumnType("datetime2");
        builder.Property(n => n.CreatedBy).HasMaxLength(256);
        builder.Property(n => n.UpdatedDate).HasColumnType("datetime2");
        builder.Property(n => n.UpdatedBy).HasMaxLength(256);
        builder.Property(n => n.RowVersion).IsRowVersion();

        builder.HasQueryFilter(n => !n.IsDeleted);

        // Relationships
        builder.HasOne(n => n.NotificationEventType)
            .WithMany(e => e.Notifications)
            .HasForeignKey(n => n.NotificationEventTypeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(n => n.NotificationChannel)
            .WithMany(c => c.Notifications)
            .HasForeignKey(n => n.NotificationChannelId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(n => n.NotificationTemplate)
            .WithMany(t => t.Notifications)
            .HasForeignKey(n => n.NotificationTemplateId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasMany(n => n.DeliveryLogs)
            .WithOne(d => d.Notification)
            .HasForeignKey(d => d.NotificationId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(n => n.InAppNotifications)
            .WithOne(i => i.Notification)
            .HasForeignKey(i => i.NotificationId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}

public class NotificationChannelConfiguration : IEntityTypeConfiguration<NotificationChannel>
{
    public void Configure(EntityTypeBuilder<NotificationChannel> builder)
    {
        builder.ToTable("NotificationChannel");

        builder.HasKey(c => c.NotificationChannelId);
        builder.Ignore(c => c.Id);

        builder.Property(c => c.ChannelCode).HasMaxLength(20).IsRequired();
        builder.Property(c => c.ChannelName).HasMaxLength(100).IsRequired();
        builder.Property(c => c.Description).HasMaxLength(500);

        // Audit fields
        builder.Property(c => c.CreatedDate).HasColumnType("datetime2");
        builder.Property(c => c.CreatedBy).HasMaxLength(256);
        builder.Property(c => c.UpdatedDate).HasColumnType("datetime2");
        builder.Property(c => c.UpdatedBy).HasMaxLength(256);
        builder.Property(c => c.RowVersion).IsRowVersion();

        builder.HasQueryFilter(c => !c.IsDeleted);
    }
}

public class NotificationEventTypeConfiguration : IEntityTypeConfiguration<NotificationEventType>
{
    public void Configure(EntityTypeBuilder<NotificationEventType> builder)
    {
        builder.ToTable("NotificationEventType");

        builder.HasKey(e => e.NotificationEventTypeId);
        builder.Ignore(e => e.Id);

        builder.Property(e => e.EventCode).HasMaxLength(50).IsRequired();
        builder.Property(e => e.EventName).HasMaxLength(200).IsRequired();
        builder.Property(e => e.Description).HasMaxLength(1000);
        builder.Property(e => e.DefaultChannels).HasMaxLength(200);

        // Audit fields
        builder.Property(e => e.CreatedDate).HasColumnType("datetime2");
        builder.Property(e => e.CreatedBy).HasMaxLength(256);
        builder.Property(e => e.UpdatedDate).HasColumnType("datetime2");
        builder.Property(e => e.UpdatedBy).HasMaxLength(256);
        builder.Property(e => e.RowVersion).IsRowVersion();

        builder.HasQueryFilter(e => !e.IsDeleted);
    }
}

public class NotificationTemplateConfiguration : IEntityTypeConfiguration<NotificationTemplate>
{
    public void Configure(EntityTypeBuilder<NotificationTemplate> builder)
    {
        builder.ToTable("NotificationTemplate");

        builder.HasKey(t => t.NotificationTemplateId);
        builder.Ignore(t => t.Id);

        builder.Property(t => t.LanguageCode).HasMaxLength(10).IsRequired();
        builder.Property(t => t.TemplateName).HasMaxLength(200).IsRequired();
        builder.Property(t => t.SubjectTemplate).HasMaxLength(500);
        builder.Property(t => t.BodyTemplate).IsRequired();
        builder.Property(t => t.PushTitleTemplate).HasMaxLength(200);

        // Audit fields
        builder.Property(t => t.CreatedDate).HasColumnType("datetime2");
        builder.Property(t => t.CreatedBy).HasMaxLength(256);
        builder.Property(t => t.UpdatedDate).HasColumnType("datetime2");
        builder.Property(t => t.UpdatedBy).HasMaxLength(256);
        builder.Property(t => t.RowVersion).IsRowVersion();

        builder.HasQueryFilter(t => !t.IsDeleted);

        // Relationships
        builder.HasOne(t => t.NotificationEventType)
            .WithMany(e => e.Templates)
            .HasForeignKey(t => t.NotificationEventTypeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(t => t.NotificationChannel)
            .WithMany(c => c.Templates)
            .HasForeignKey(t => t.NotificationChannelId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}

public class NotificationDeliveryLogConfiguration : IEntityTypeConfiguration<NotificationDeliveryLog>
{
    public void Configure(EntityTypeBuilder<NotificationDeliveryLog> builder)
    {
        builder.ToTable("NotificationDeliveryLog");

        builder.HasKey(d => d.NotificationDeliveryLogId);
        builder.Ignore(d => d.Id);

        builder.Property(d => d.AttemptedAt).HasColumnType("datetime2");
        builder.Property(d => d.DeliveredAt).HasColumnType("datetime2");
        builder.Property(d => d.Outcome).HasMaxLength(20).IsRequired();
        builder.Property(d => d.GatewayMessageId).HasMaxLength(200);
        builder.Property(d => d.GatewayResponse).HasMaxLength(2000);
        builder.Property(d => d.ErrorCode).HasMaxLength(50);
        builder.Property(d => d.ErrorMessage).HasMaxLength(1000);

        // Audit fields
        builder.Property(d => d.CreatedDate).HasColumnType("datetime2");
        builder.Property(d => d.CreatedBy).HasMaxLength(256);
        builder.Property(d => d.UpdatedDate).HasColumnType("datetime2");
        builder.Property(d => d.UpdatedBy).HasMaxLength(256);
        builder.Property(d => d.RowVersion).IsRowVersion();

        builder.HasQueryFilter(d => !d.IsDeleted);
    }
}

public class InAppNotificationConfiguration : IEntityTypeConfiguration<InAppNotification>
{
    public void Configure(EntityTypeBuilder<InAppNotification> builder)
    {
        builder.ToTable("InAppNotification");

        builder.HasKey(i => i.InAppNotificationId);
        builder.Ignore(i => i.Id);

        builder.Property(i => i.Title).HasMaxLength(200).IsRequired();
        builder.Property(i => i.Message).HasMaxLength(2000).IsRequired();
        builder.Property(i => i.ActionUrl).HasMaxLength(1000);
        builder.Property(i => i.IconType).HasMaxLength(50);
        builder.Property(i => i.ReadAt).HasColumnType("datetime2");
        builder.Property(i => i.ExpiresAt).HasColumnType("datetime2");

        // Audit fields
        builder.Property(i => i.CreatedDate).HasColumnType("datetime2");
        builder.Property(i => i.CreatedBy).HasMaxLength(256);
        builder.Property(i => i.UpdatedDate).HasColumnType("datetime2");
        builder.Property(i => i.UpdatedBy).HasMaxLength(256);
        builder.Property(i => i.RowVersion).IsRowVersion();

        builder.HasQueryFilter(i => !i.IsDeleted);
    }
}

public class UserNotificationPreferenceConfiguration : IEntityTypeConfiguration<UserNotificationPreference>
{
    public void Configure(EntityTypeBuilder<UserNotificationPreference> builder)
    {
        builder.ToTable("UserNotificationPreference");

        builder.HasKey(p => p.UserNotificationPreferenceId);
        builder.Ignore(p => p.Id);

        builder.Property(p => p.QuietHoursStart).HasColumnType("time");
        builder.Property(p => p.QuietHoursEnd).HasColumnType("time");

        // Audit fields
        builder.Property(p => p.CreatedDate).HasColumnType("datetime2");
        builder.Property(p => p.CreatedBy).HasMaxLength(256);
        builder.Property(p => p.UpdatedDate).HasColumnType("datetime2");
        builder.Property(p => p.UpdatedBy).HasMaxLength(256);
        builder.Property(p => p.RowVersion).IsRowVersion();

        builder.HasQueryFilter(p => !p.IsDeleted);

        // Relationships
        builder.HasOne(p => p.NotificationChannel)
            .WithMany(c => c.UserPreferences)
            .HasForeignKey(p => p.NotificationChannelId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(p => p.NotificationEventType)
            .WithMany(e => e.UserPreferences)
            .HasForeignKey(p => p.NotificationEventTypeId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}

public class NotificationOptOutConfiguration : IEntityTypeConfiguration<NotificationOptOut>
{
    public void Configure(EntityTypeBuilder<NotificationOptOut> builder)
    {
        builder.ToTable("NotificationOptOut");

        builder.HasKey(o => o.NotificationOptOutId);
        builder.Ignore(o => o.Id);

        builder.Property(o => o.OptedOutAt).HasColumnType("datetime2");
        builder.Property(o => o.Reason).HasMaxLength(500);
        builder.Property(o => o.OptedBackInAt).HasColumnType("datetime2");

        // Audit fields
        builder.Property(o => o.CreatedDate).HasColumnType("datetime2");
        builder.Property(o => o.CreatedBy).HasMaxLength(256);
        builder.Property(o => o.UpdatedDate).HasColumnType("datetime2");
        builder.Property(o => o.UpdatedBy).HasMaxLength(256);
        builder.Property(o => o.RowVersion).IsRowVersion();

        builder.HasQueryFilter(o => !o.IsDeleted);

        // Relationships
        builder.HasOne(o => o.NotificationChannel)
            .WithMany(c => c.OptOuts)
            .HasForeignKey(o => o.NotificationChannelId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
