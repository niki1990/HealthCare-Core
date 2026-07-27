using HealthCare.Auth.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Auth.Infrastructure.Persistence.Configurations;

public class UserRoleConfiguration : IEntityTypeConfiguration<UserRole>
{
    public void Configure(EntityTypeBuilder<UserRole> builder)
    {
        builder.ToTable("UserRole");
        builder.HasKey(ur => ur.UserRoleId);
        builder.Ignore(ur => ur.Id);

        builder.Property(ur => ur.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(ur => ur.UpdatedDate).IsRequired();
        builder.Property(ur => ur.UpdatedBy).HasMaxLength(256).IsRequired();
        builder.Property(ur => ur.RowVersion).IsRowVersion();

        builder.HasOne(ur => ur.User)
            .WithMany(u => u.UserRoles)
            .HasForeignKey(ur => ur.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(ur => ur.Role)
            .WithMany(r => r.UserRoles)
            .HasForeignKey(ur => ur.RoleId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(ur => !ur.IsDeleted);
    }
}
