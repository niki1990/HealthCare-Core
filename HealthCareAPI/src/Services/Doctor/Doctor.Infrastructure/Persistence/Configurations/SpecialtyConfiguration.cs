using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class SpecialtyConfiguration : IEntityTypeConfiguration<Specialty>
{
    public void Configure(EntityTypeBuilder<Specialty> builder)
    {
        builder.ToTable("Specialty");
        builder.HasKey(s => s.SpecialtyId);
        builder.Ignore(s => s.Id);

        builder.Property(s => s.SpecialtyCode).HasMaxLength(20).IsRequired();
        builder.Property(s => s.SpecialtyName).HasMaxLength(200).IsRequired();
        builder.Property(s => s.Description).HasMaxLength(1000);
        builder.Property(s => s.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(s => s.UpdatedBy).HasMaxLength(256);
        builder.Property(s => s.RowVersion).IsRowVersion();

        builder.HasIndex(s => s.SpecialtyCode).IsUnique();

        builder.HasQueryFilter(s => !s.IsDeleted);
    }
}
