using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DepartmentConfiguration : IEntityTypeConfiguration<Department>
{
    public void Configure(EntityTypeBuilder<Department> builder)
    {
        builder.ToTable("Department");
        builder.HasKey(d => d.DepartmentId);
        builder.Ignore(d => d.Id);

        builder.Property(d => d.DepartmentCode).HasMaxLength(20).IsRequired();
        builder.Property(d => d.DepartmentName).HasMaxLength(200).IsRequired();
        builder.Property(d => d.Location).HasMaxLength(200);
        builder.Property(d => d.ContactPhone).HasMaxLength(20);
        builder.Property(d => d.ContactEmail).HasMaxLength(320);
        builder.Property(d => d.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(d => d.UpdatedBy).HasMaxLength(256);
        builder.Property(d => d.RowVersion).IsRowVersion();

        builder.HasIndex(d => d.DepartmentCode).IsUnique();

        builder.HasQueryFilter(d => !d.IsDeleted);
    }
}
