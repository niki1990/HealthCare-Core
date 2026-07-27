using Microsoft.EntityFrameworkCore;

namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// DbContext for the centralized AuditDB. Used by all microservices to write audit logs.
/// </summary>
public class AuditDbContext : DbContext
{
    public AuditDbContext(DbContextOptions<AuditDbContext> options) : base(options) { }

    public DbSet<AuditLogEntity> AuditLogs => Set<AuditLogEntity>();
    public DbSet<ApiAccessLogEntity> ApiAccessLogs => Set<ApiAccessLogEntity>();
    public DbSet<SecurityEventEntity> SecurityEvents => Set<SecurityEventEntity>();
    public DbSet<DataAccessLogEntity> DataAccessLogs => Set<DataAccessLogEntity>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AuditLogEntity>(e =>
        {
            e.ToTable("AuditLog");
            e.HasKey(x => x.AuditLogId);
            e.Property(x => x.EntityName).HasMaxLength(100).IsRequired();
            e.Property(x => x.EntityId).HasMaxLength(100).IsRequired();
            e.Property(x => x.UserId).HasMaxLength(256);
            e.Property(x => x.Username).HasMaxLength(256);
            e.Property(x => x.UserRole).HasMaxLength(100);
            e.Property(x => x.IpAddress).HasMaxLength(45);
            e.Property(x => x.UserAgent).HasMaxLength(1024);
            e.Property(x => x.CorrelationId).HasMaxLength(100);
            e.Property(x => x.SessionId).HasMaxLength(200);
            e.Property(x => x.Description).HasMaxLength(2000);
            e.Property(x => x.ErrorMessage).HasMaxLength(2000);
        });

        modelBuilder.Entity<ApiAccessLogEntity>(e =>
        {
            e.ToTable("ApiAccessLog");
            e.HasKey(x => x.ApiAccessLogId);
            e.Property(x => x.HttpMethod).HasMaxLength(10).IsRequired();
            e.Property(x => x.Endpoint).HasMaxLength(500).IsRequired();
            e.Property(x => x.QueryString).HasMaxLength(2000);
            e.Property(x => x.UserId).HasMaxLength(256);
            e.Property(x => x.Username).HasMaxLength(256);
            e.Property(x => x.IpAddress).HasMaxLength(45);
            e.Property(x => x.UserAgent).HasMaxLength(1024);
            e.Property(x => x.CorrelationId).HasMaxLength(100);
            e.Property(x => x.ErrorMessage).HasMaxLength(2000);
        });

        modelBuilder.Entity<SecurityEventEntity>(e =>
        {
            e.ToTable("SecurityEvent");
            e.HasKey(x => x.SecurityEventId);
            e.Property(x => x.EventType).HasMaxLength(50).IsRequired();
            e.Property(x => x.UserId).HasMaxLength(256);
            e.Property(x => x.Username).HasMaxLength(256);
            e.Property(x => x.IpAddress).HasMaxLength(45);
            e.Property(x => x.UserAgent).HasMaxLength(1024);
            e.Property(x => x.DeviceInfo).HasMaxLength(512);
            e.Property(x => x.GeoLocation).HasMaxLength(200);
            e.Property(x => x.CorrelationId).HasMaxLength(100);
            e.Property(x => x.FailureReason).HasMaxLength(500);
            e.Property(x => x.Details).HasMaxLength(2000);
        });

        modelBuilder.Entity<DataAccessLogEntity>(e =>
        {
            e.ToTable("DataAccessLog");
            e.HasKey(x => x.DataAccessLogId);
            e.Property(x => x.UserId).HasMaxLength(256).IsRequired();
            e.Property(x => x.Username).HasMaxLength(256).IsRequired();
            e.Property(x => x.UserRole).HasMaxLength(100);
            e.Property(x => x.PatientId).HasMaxLength(100).IsRequired();
            e.Property(x => x.ResourceType).HasMaxLength(100).IsRequired();
            e.Property(x => x.ResourceId).HasMaxLength(100);
            e.Property(x => x.AccessPurpose).HasMaxLength(200);
            e.Property(x => x.IpAddress).HasMaxLength(45);
            e.Property(x => x.CorrelationId).HasMaxLength(100);
            e.Property(x => x.Details).HasMaxLength(1000);
        });

        base.OnModelCreating(modelBuilder);
    }
}

// EF Entities for AuditDB
public class AuditLogEntity
{
    public Guid AuditLogId { get; set; } = Guid.NewGuid();
    public Guid AuditServiceId { get; set; }
    public Guid AuditActionId { get; set; }
    public string EntityName { get; set; } = string.Empty;
    public string EntityId { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? Username { get; set; }
    public string? UserRole { get; set; }
    public string? IpAddress { get; set; }
    public string? UserAgent { get; set; }
    public string? CorrelationId { get; set; }
    public string? SessionId { get; set; }
    public string? OldValues { get; set; }
    public string? NewValues { get; set; }
    public string? ChangedFields { get; set; }
    public string? Description { get; set; }
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    public bool IsSuccessful { get; set; }
    public string? ErrorMessage { get; set; }
}

public class ApiAccessLogEntity
{
    public Guid ApiAccessLogId { get; set; } = Guid.NewGuid();
    public Guid AuditServiceId { get; set; }
    public string HttpMethod { get; set; } = string.Empty;
    public string Endpoint { get; set; } = string.Empty;
    public string? QueryString { get; set; }
    public string? UserId { get; set; }
    public string? Username { get; set; }
    public string? IpAddress { get; set; }
    public string? UserAgent { get; set; }
    public string? CorrelationId { get; set; }
    public DateTime RequestedAt { get; set; }
    public DateTime? ResponseAt { get; set; }
    public int? DurationMs { get; set; }
    public int HttpStatusCode { get; set; }
    public bool IsSuccessful { get; set; }
    public string? ErrorMessage { get; set; }
}

public class SecurityEventEntity
{
    public Guid SecurityEventId { get; set; } = Guid.NewGuid();
    public Guid AuditServiceId { get; set; }
    public string EventType { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? Username { get; set; }
    public string? IpAddress { get; set; }
    public string? UserAgent { get; set; }
    public string? DeviceInfo { get; set; }
    public string? GeoLocation { get; set; }
    public string? CorrelationId { get; set; }
    public bool IsSuccessful { get; set; }
    public string? FailureReason { get; set; }
    public byte? RiskScore { get; set; }
    public string? Details { get; set; }
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
}

public class DataAccessLogEntity
{
    public Guid DataAccessLogId { get; set; } = Guid.NewGuid();
    public Guid AuditServiceId { get; set; }
    public string UserId { get; set; } = string.Empty;
    public string Username { get; set; } = string.Empty;
    public string? UserRole { get; set; }
    public string PatientId { get; set; } = string.Empty;
    public string ResourceType { get; set; } = string.Empty;
    public string? ResourceId { get; set; }
    public string? AccessPurpose { get; set; }
    public string? IpAddress { get; set; }
    public string? CorrelationId { get; set; }
    public DateTime AccessedAt { get; set; } = DateTime.UtcNow;
    public bool WasEmergencyAccess { get; set; }
    public string? Details { get; set; }
}
