using HealthCare.Auth.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Auth.Infrastructure.Persistence.Configurations;

public class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> builder)
    {
        builder.ToTable("User");
        builder.HasKey(u => u.UserId);
        builder.Ignore(u => u.Id);
        builder.Ignore(u => u.DomainEvents);

        builder.Property(u => u.Username).HasMaxLength(256).IsRequired();
        builder.Property(u => u.Email).HasMaxLength(320).IsRequired();
        builder.Property(u => u.NormalizedEmail).HasMaxLength(320).IsRequired();
        builder.Property(u => u.PasswordHash).HasMaxLength(1024).IsRequired();
        builder.Property(u => u.PasswordSalt).HasMaxLength(256).IsRequired();
        builder.Property(u => u.FirstName).HasMaxLength(100).IsRequired();
        builder.Property(u => u.LastName).HasMaxLength(100).IsRequired();
        builder.Property(u => u.PhoneNumber).HasMaxLength(20);
        builder.Property(u => u.ExternalId).HasMaxLength(256);
        builder.Property(u => u.ExternalProvider).HasMaxLength(100);
        builder.Property(u => u.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(u => u.UpdatedDate).IsRequired();
        builder.Property(u => u.UpdatedBy).HasMaxLength(256).IsRequired();
        builder.Property(u => u.RowVersion).IsRowVersion();

        builder.HasIndex(u => u.Email).IsUnique();
        builder.HasIndex(u => u.NormalizedEmail).IsUnique();
        builder.HasIndex(u => u.Username).IsUnique();

        builder.HasQueryFilter(u => !u.IsDeleted);
    }
}
