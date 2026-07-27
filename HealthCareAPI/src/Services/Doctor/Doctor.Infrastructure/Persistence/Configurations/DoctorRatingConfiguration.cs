using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DoctorRatingConfiguration : IEntityTypeConfiguration<DoctorRating>
{
    public void Configure(EntityTypeBuilder<DoctorRating> builder)
    {
        builder.ToTable("DoctorRating");
        builder.HasKey(dr => dr.DoctorRatingId);
        builder.Ignore(dr => dr.Id);

        builder.Property(dr => dr.ReviewTitle).HasMaxLength(200);
        builder.Property(dr => dr.ReviewText).HasMaxLength(2000);
        builder.Property(dr => dr.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(dr => dr.UpdatedBy).HasMaxLength(256);
        builder.Property(dr => dr.RowVersion).IsRowVersion();

        builder.HasOne(dr => dr.Doctor)
            .WithMany(d => d.DoctorRatings)
            .HasForeignKey(dr => dr.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(dr => !dr.IsDeleted);
    }
}
