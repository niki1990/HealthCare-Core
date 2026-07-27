using HealthCare.Auth.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Auth.Infrastructure.Persistence.Configurations;

public class RolePermissionConfiguration : IEntityTypeConfiguration<RolePermission>
{
    public void Configure(EntityTypeBuilder<RolePermission> builder)
    {
        builder.ToTable("RolePermission");
        builder.HasKey(rp => rp.RolePermissionId);
        builder.Ignore(rp => rp.Id);

        builder.Property(rp => rp.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(rp => rp.UpdatedBy).HasMaxLength(256).IsRequired();
        builder.Property(rp => rp.RowVersion).IsRowVersion();

        builder.HasOne(rp => rp.Role)
            .WithMany(r => r.RolePermissions)
            .HasForeignKey(rp => rp.RoleId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(rp => rp.Permission)
            .WithMany(p => p.RolePermissions)
            .HasForeignKey(rp => rp.PermissionId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(rp => !rp.IsDeleted);
    }
}
