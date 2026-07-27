using Microsoft.Extensions.Logging;

namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// Implementation of IAuditLogger that writes to the centralized AuditDB.
/// Uses fire-and-forget pattern to avoid slowing down the main request.
/// </summary>
public sealed class AuditLogger : IAuditLogger
{
    private readonly AuditDbContext _auditDb;
    private readonly ILogger<AuditLogger> _logger;

    public AuditLogger(AuditDbContext auditDb, ILogger<AuditLogger> logger)
    {
        _auditDb = auditDb;
        _logger = logger;
    }

    public async Task LogAsync(AuditEntry entry, CancellationToken ct = default)
    {
        try
        {
            _auditDb.AuditLogs.Add(new AuditLogEntity
            {
                AuditServiceId = entry.AuditServiceId,
                AuditActionId = entry.AuditActionId,
                EntityName = entry.EntityName,
                EntityId = entry.EntityId,
                UserId = entry.UserId,
                Username = entry.Username,
                UserRole = entry.UserRole,
                IpAddress = entry.IpAddress,
                UserAgent = entry.UserAgent,
                CorrelationId = entry.CorrelationId,
                SessionId = entry.SessionId,
                OldValues = entry.OldValues,
                NewValues = entry.NewValues,
                ChangedFields = entry.ChangedFields,
                Description = entry.Description,
                Timestamp = DateTime.UtcNow,
                IsSuccessful = entry.IsSuccessful,
                ErrorMessage = entry.ErrorMessage
            });

            await _auditDb.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to write audit log for {EntityName}:{EntityId}",
                entry.EntityName, entry.EntityId);
        }
    }

    public async Task LogApiAccessAsync(ApiAccessEntry entry, CancellationToken ct = default)
    {
        try
        {
            _auditDb.ApiAccessLogs.Add(new ApiAccessLogEntity
            {
                AuditServiceId = entry.AuditServiceId,
                HttpMethod = entry.HttpMethod,
                Endpoint = entry.Endpoint,
                QueryString = entry.QueryString,
                UserId = entry.UserId,
                Username = entry.Username,
                IpAddress = entry.IpAddress,
                UserAgent = entry.UserAgent,
                CorrelationId = entry.CorrelationId,
                RequestedAt = entry.RequestedAt,
                ResponseAt = entry.ResponseAt,
                DurationMs = entry.DurationMs,
                HttpStatusCode = entry.HttpStatusCode,
                IsSuccessful = entry.IsSuccessful,
                ErrorMessage = entry.ErrorMessage
            });

            await _auditDb.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to write API access log for {Method} {Endpoint}",
                entry.HttpMethod, entry.Endpoint);
        }
    }

    public async Task LogSecurityEventAsync(SecurityEventEntry entry, CancellationToken ct = default)
    {
        try
        {
            _auditDb.SecurityEvents.Add(new SecurityEventEntity
            {
                AuditServiceId = entry.AuditServiceId,
                EventType = entry.EventType,
                UserId = entry.UserId,
                Username = entry.Username,
                IpAddress = entry.IpAddress,
                UserAgent = entry.UserAgent,
                DeviceInfo = entry.DeviceInfo,
                CorrelationId = entry.CorrelationId,
                IsSuccessful = entry.IsSuccessful,
                FailureReason = entry.FailureReason,
                RiskScore = entry.RiskScore,
                Details = entry.Details,
                Timestamp = DateTime.UtcNow
            });

            await _auditDb.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to write security event {EventType}", entry.EventType);
        }
    }

    public async Task LogDataAccessAsync(DataAccessEntry entry, CancellationToken ct = default)
    {
        try
        {
            _auditDb.DataAccessLogs.Add(new DataAccessLogEntity
            {
                AuditServiceId = entry.AuditServiceId,
                UserId = entry.UserId,
                Username = entry.Username,
                UserRole = entry.UserRole,
                PatientId = entry.PatientId,
                ResourceType = entry.ResourceType,
                ResourceId = entry.ResourceId,
                AccessPurpose = entry.AccessPurpose,
                IpAddress = entry.IpAddress,
                CorrelationId = entry.CorrelationId,
                AccessedAt = DateTime.UtcNow,
                WasEmergencyAccess = entry.WasEmergencyAccess,
                Details = entry.Details
            });

            await _auditDb.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to write data access log for patient {PatientId}", entry.PatientId);
        }
    }
}
