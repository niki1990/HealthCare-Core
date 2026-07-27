using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DoctorQualificationConfiguration : IEntityTypeConfiguration<DoctorQualification>
{
    public void Configure(EntityTypeBuilder<DoctorQualification> builder)
    {
        builder.ToTable("DoctorQualification");
        builder.HasKey(dq => dq.DoctorQualificationId);
        builder.Ignore(dq => dq.Id);

        builder.Property(dq => dq.QualificationName).HasMaxLength(300).IsRequired();
        builder.Property(dq => dq.IssuingInstitution).HasMaxLength(300).IsRequired();
        builder.Property(dq => dq.IssuingCountry).HasMaxLength(100);
        builder.Property(dq => dq.CertificateNumber).HasMaxLength(100);
        builder.Property(dq => dq.DocumentUrl).HasMaxLength(1000);
        builder.Property(dq => dq.VerifiedBy).HasMaxLength(256);
        builder.Property(dq => dq.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(dq => dq.UpdatedBy).HasMaxLength(256);
        builder.Property(dq => dq.RowVersion).IsRowVersion();

        builder.HasOne(dq => dq.Doctor)
            .WithMany(d => d.DoctorQualifications)
            .HasForeignKey(dq => dq.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(dq => dq.QualificationType)
            .WithMany(qt => qt.DoctorQualifications)
            .HasForeignKey(dq => dq.QualificationTypeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(dq => !dq.IsDeleted);
    }
}
