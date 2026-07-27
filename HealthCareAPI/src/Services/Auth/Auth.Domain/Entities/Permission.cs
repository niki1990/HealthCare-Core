using HealthCare.SharedKernel.Domain;

namespace HealthCare.Auth.Domain.Entities;

public class Permission : AuditableEntity
{
    public Guid PermissionId { get; set; }
    public string PermissionKey { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;

    // Navigation properties
    public ICollection<RolePermission> RolePermissions { get; set; } = [];
}
