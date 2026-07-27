using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Patient.Infrastructure.Persistence.Configurations;

public class PatientConfiguration : IEntityTypeConfiguration<Domain.Entities.Patient>
{
    public void Configure(EntityTypeBuilder<Domain.Entities.Patient> builder)
    {
        builder.ToTable("Patient");
        builder.HasKey(p => p.PatientId);
        builder.Ignore(p => p.Id);
        builder.Ignore(p => p.DomainEvents);

        builder.Property(p => p.PatientNumber).HasMaxLength(20).IsRequired();
        builder.Property(p => p.FirstName).HasMaxLength(100).IsRequired();
        builder.Property(p => p.MiddleName).HasMaxLength(100);
        builder.Property(p => p.LastName).HasMaxLength(100).IsRequired();
        builder.Property(p => p.NationalId).HasMaxLength(50);
        builder.Property(p => p.PassportNumber).HasMaxLength(50);
        builder.Property(p => p.Nationality).HasMaxLength(100);
        builder.Property(p => p.PrimaryPhone).HasMaxLength(20).IsRequired();
        builder.Property(p => p.SecondaryPhone).HasMaxLength(20);
        builder.Property(p => p.Email).HasMaxLength(320);
        builder.Property(p => p.AddressLine1).HasMaxLength(200);
        builder.Property(p => p.AddressLine2).HasMaxLength(200);
        builder.Property(p => p.City).HasMaxLength(100);
        builder.Property(p => p.State).HasMaxLength(100);
        builder.Property(p => p.PostalCode).HasMaxLength(20);
        builder.Property(p => p.Country).HasMaxLength(100);
        builder.Property(p => p.ProfilePhotoUrl).HasMaxLength(1000);
        builder.Property(p => p.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(p => p.UpdatedBy).HasMaxLength(256).IsRequired();
        builder.Property(p => p.RowVersion).IsRowVersion();

        builder.HasIndex(p => p.PatientNumber).IsUnique();
        builder.HasIndex(p => p.UserId).IsUnique();

        builder.HasOne(p => p.Gender).WithMany().HasForeignKey(p => p.GenderId);
        builder.HasOne(p => p.MaritalStatus).WithMany().HasForeignKey(p => p.MaritalStatusId);
        builder.HasOne(p => p.BloodType).WithMany().HasForeignKey(p => p.BloodTypeId);

        builder.HasQueryFilter(p => !p.IsDeleted);
    }
}
