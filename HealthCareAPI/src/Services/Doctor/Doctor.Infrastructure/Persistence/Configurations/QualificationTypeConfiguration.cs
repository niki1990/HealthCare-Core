using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class QualificationTypeConfiguration : IEntityTypeConfiguration<QualificationType>
{
    public void Configure(EntityTypeBuilder<QualificationType> builder)
    {
        builder.ToTable("QualificationType");
        builder.HasKey(qt => qt.QualificationTypeId);
        builder.Ignore(qt => qt.Id);

        builder.Property(qt => qt.TypeCode).HasMaxLength(20).IsRequired();
        builder.Property(qt => qt.TypeName).HasMaxLength(100).IsRequired();
        builder.Property(qt => qt.Description).HasMaxLength(500);
        builder.Property(qt => qt.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(qt => qt.UpdatedBy).HasMaxLength(256);
        builder.Property(qt => qt.RowVersion).IsRowVersion();

        builder.HasIndex(qt => qt.TypeCode).IsUnique();

        builder.HasQueryFilter(qt => !qt.IsDeleted);
    }
}
