using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DoctorConfiguration : IEntityTypeConfiguration<Domain.Entities.Doctor>
{
    public void Configure(EntityTypeBuilder<Domain.Entities.Doctor> builder)
    {
        builder.ToTable("Doctor");
        builder.HasKey(d => d.DoctorId);
        builder.Ignore(d => d.Id);
        builder.Ignore(d => d.DomainEvents);

        builder.Property(d => d.UserId).IsRequired();
        builder.Property(d => d.DoctorNumber).HasMaxLength(20).IsRequired();
        builder.Property(d => d.FirstName).HasMaxLength(100).IsRequired();
        builder.Property(d => d.MiddleName).HasMaxLength(100);
        builder.Property(d => d.LastName).HasMaxLength(100).IsRequired();
        builder.Property(d => d.Title).HasMaxLength(50);
        builder.Property(d => d.Suffix).HasMaxLength(50);
        builder.Property(d => d.LicenseNumber).HasMaxLength(100).IsRequired();
        builder.Property(d => d.LicenseState).HasMaxLength(100);
        builder.Property(d => d.NpiNumber).HasMaxLength(20);
        builder.Property(d => d.DeaNumber).HasMaxLength(20);
        builder.Property(d => d.GenderCode).HasMaxLength(10);
        builder.Property(d => d.PrimaryPhone).HasMaxLength(20).IsRequired();
        builder.Property(d => d.SecondaryPhone).HasMaxLength(20);
        builder.Property(d => d.Email).HasMaxLength(320).IsRequired();
        builder.Property(d => d.Biography);
        builder.Property(d => d.ProfilePhotoUrl).HasMaxLength(1000);
        builder.Property(d => d.ConsultationFee).HasColumnType("decimal(18,2)");
        builder.Property(d => d.FollowUpFee).HasColumnType("decimal(18,2)");
        builder.Property(d => d.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(d => d.UpdatedBy).HasMaxLength(256);
        builder.Property(d => d.RowVersion).IsRowVersion();

        builder.HasIndex(d => d.Email).IsUnique();
        builder.HasIndex(d => d.DoctorNumber).IsUnique();
        builder.HasIndex(d => d.LicenseNumber).IsUnique();
        builder.HasIndex(d => d.UserId).IsUnique();

        builder.HasOne(d => d.Department)
            .WithMany(dep => dep.Doctors)
            .HasForeignKey(d => d.DepartmentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(d => d.PrimarySpecialty)
            .WithMany()
            .HasForeignKey(d => d.PrimarySpecialtyId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(d => !d.IsDeleted);
    }
}
