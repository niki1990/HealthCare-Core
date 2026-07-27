using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DoctorSpecialtyConfiguration : IEntityTypeConfiguration<DoctorSpecialty>
{
    public void Configure(EntityTypeBuilder<DoctorSpecialty> builder)
    {
        builder.ToTable("DoctorSpecialty");
        builder.HasKey(ds => ds.DoctorSpecialtyId);
        builder.Ignore(ds => ds.Id);

        builder.Property(ds => ds.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(ds => ds.UpdatedBy).HasMaxLength(256);
        builder.Property(ds => ds.RowVersion).IsRowVersion();

        builder.HasOne(ds => ds.Doctor)
            .WithMany(d => d.DoctorSpecialties)
            .HasForeignKey(ds => ds.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(ds => ds.Specialty)
            .WithMany(s => s.DoctorSpecialties)
            .HasForeignKey(ds => ds.SpecialtyId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(ds => !ds.IsDeleted);
    }
}
