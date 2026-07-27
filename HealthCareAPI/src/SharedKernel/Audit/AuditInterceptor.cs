using System.Text.Json;
using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// EF Core SaveChanges interceptor that automatically captures entity changes
/// (Create, Update, Delete) and writes them to AuditDB with old/new values.
/// This is the core of automatic audit logging in the system.
/// </summary>
public sealed class AuditInterceptor : SaveChangesInterceptor
{
    private readonly IServiceProvider _serviceProvider;
    private readonly Guid _serviceId;
    private readonly Guid _createActionId;
    private readonly Guid _updateActionId;
    private readonly Guid _deleteActionId;

    public AuditInterceptor(
        IServiceProvider serviceProvider,
        AuditServiceConfig config)
    {
        _serviceProvider = serviceProvider;
        _serviceId = config.ServiceId;
        _createActionId = config.CreateActionId;
        _updateActionId = config.UpdateActionId;
        _deleteActionId = config.DeleteActionId;
    }

    public override async ValueTask<int> SavedChangesAsync(
        SaveChangesCompletedEventData eventData,
        int result,
        CancellationToken cancellationToken = default)
    {
        if (eventData.Context is null) return result;

        // We capture after save so we know it succeeded
        // Note: This means we can't capture original values for updates here
        // For full old/new value capture, use SavingChangesAsync instead
        return result;
    }

    public override async ValueTask<InterceptionResult<int>> SavingChangesAsync(
        DbContextEventData eventData,
        InterceptionResult<int> result,
        CancellationToken cancellationToken = default)
    {
        if (eventData.Context is null) return result;

        var entries = eventData.Context.ChangeTracker
            .Entries<BaseEntity>()
            .Where(e => e.State is EntityState.Added or EntityState.Modified or EntityState.Deleted)
            .ToList();

        if (entries.Count == 0) return result;

        using var scope = _serviceProvider.CreateScope();
        var auditLogger = scope.ServiceProvider.GetService<IAuditLogger>();
        if (auditLogger is null) return result;

        foreach (var entry in entries)
        {
            var entityName = entry.Entity.GetType().Name;
            var entityId = GetEntityId(entry);

            var (actionId, oldValues, newValues, changedFields) = entry.State switch
            {
                EntityState.Added => (
                    _createActionId,
                    (string?)null,
                    SerializeEntity(entry),
                    (string?)null),
                EntityState.Modified => (
                    _updateActionId,
                    SerializeOriginalValues(entry),
                    SerializeCurrentValues(entry),
                    string.Join(",", entry.Properties
                        .Where(p => p.IsModified)
                        .Select(p => p.Metadata.Name))),
                EntityState.Deleted => (
                    _deleteActionId,
                    SerializeEntity(entry),
                    (string?)null,
                    (string?)null),
                _ => (Guid.Empty, (string?)null, (string?)null, (string?)null)
            };

            if (actionId == Guid.Empty) continue;

            var auditEntry = new AuditEntry(
                AuditServiceId: _serviceId,
                AuditActionId: actionId,
                EntityName: entityName,
                EntityId: entityId,
                UserId: entry.Entity.CreatedBy,
                Username: null,
                UserRole: null,
                IpAddress: null,
                UserAgent: null,
                CorrelationId: null,
                SessionId: null,
                OldValues: oldValues,
                NewValues: newValues,
                ChangedFields: changedFields,
                Description: $"{entry.State} {entityName} ({entityId})",
                IsSuccessful: true,
                ErrorMessage: null);

            _ = Task.Run(() => auditLogger.LogAsync(auditEntry, cancellationToken));
        }

        return result;
    }

    private static string GetEntityId(Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry)
    {
        var keyProperties = entry.Metadata.FindPrimaryKey()?.Properties;
        if (keyProperties is null || keyProperties.Count == 0)
            return entry.Entity.GetHashCode().ToString();

        return string.Join(",", keyProperties.Select(p => entry.Property(p.Name).CurrentValue?.ToString() ?? ""));
    }

    private static string? SerializeEntity(Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry)
    {
        try
        {
            var dict = entry.Properties
                .Where(p => !p.Metadata.IsShadowProperty() && p.Metadata.Name != "RowVersion")
                .ToDictionary(p => p.Metadata.Name, p => p.CurrentValue);
            return JsonSerializer.Serialize(dict);
        }
        catch { return null; }
    }

    private static string? SerializeOriginalValues(Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry)
    {
        try
        {
            var dict = entry.Properties
                .Where(p => p.IsModified && !p.Metadata.IsShadowProperty() && p.Metadata.Name != "RowVersion")
                .ToDictionary(p => p.Metadata.Name, p => p.OriginalValue);
            return JsonSerializer.Serialize(dict);
        }
        catch { return null; }
    }

    private static string? SerializeCurrentValues(Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry)
    {
        try
        {
            var dict = entry.Properties
                .Where(p => p.IsModified && !p.Metadata.IsShadowProperty() && p.Metadata.Name != "RowVersion")
                .ToDictionary(p => p.Metadata.Name, p => p.CurrentValue);
            return JsonSerializer.Serialize(dict);
        }
        catch { return null; }
    }
}

/// <summary>
/// Configuration for the audit service IDs. Each microservice registers its own IDs
/// matching the AuditService and AuditAction lookup tables in AuditDB.
/// </summary>
public record AuditServiceConfig(
    Guid ServiceId,
    Guid CreateActionId,
    Guid UpdateActionId,
    Guid DeleteActionId);
