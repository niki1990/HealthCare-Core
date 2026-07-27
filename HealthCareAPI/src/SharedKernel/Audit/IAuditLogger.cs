namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// Interface for logging audit events to the centralized AuditDB.
/// </summary>
public interface IAuditLogger
{
    Task LogAsync(AuditEntry entry, CancellationToken ct = default);
    Task LogApiAccessAsync(ApiAccessEntry entry, CancellationToken ct = default);
    Task LogSecurityEventAsync(SecurityEventEntry entry, CancellationToken ct = default);
    Task LogDataAccessAsync(DataAccessEntry entry, CancellationToken ct = default);
}

public record AuditEntry(
    Guid AuditServiceId,
    Guid AuditActionId,
    string EntityName,
    string EntityId,
    string? UserId,
    string? Username,
    string? UserRole,
    string? IpAddress,
    string? UserAgent,
    string? CorrelationId,
    string? SessionId,
    string? OldValues,
    string? NewValues,
    string? ChangedFields,
    string? Description,
    bool IsSuccessful,
    string? ErrorMessage);

public record ApiAccessEntry(
    Guid AuditServiceId,
    string HttpMethod,
    string Endpoint,
    string? QueryString,
    string? UserId,
    string? Username,
    string? IpAddress,
    string? UserAgent,
    string? CorrelationId,
    DateTime RequestedAt,
    DateTime? ResponseAt,
    int? DurationMs,
    int HttpStatusCode,
    bool IsSuccessful,
    string? ErrorMessage);

public record SecurityEventEntry(
    Guid AuditServiceId,
    string EventType,
    string? UserId,
    string? Username,
    string? IpAddress,
    string? UserAgent,
    string? DeviceInfo,
    string? CorrelationId,
    bool IsSuccessful,
    string? FailureReason,
    byte? RiskScore,
    string? Details);

public record DataAccessEntry(
    Guid AuditServiceId,
    string UserId,
    string Username,
    string? UserRole,
    string PatientId,
    string ResourceType,
    string? ResourceId,
    string? AccessPurpose,
    string? IpAddress,
    string? CorrelationId,
    bool WasEmergencyAccess,
    string? Details);
