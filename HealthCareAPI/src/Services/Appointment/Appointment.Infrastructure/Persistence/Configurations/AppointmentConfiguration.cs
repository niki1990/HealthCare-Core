using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Appointment.Infrastructure.Persistence.Configurations;

public class AppointmentConfiguration : IEntityTypeConfiguration<Domain.Entities.Appointment>
{
    public void Configure(EntityTypeBuilder<Domain.Entities.Appointment> builder)
    {
        builder.ToTable("Appointment");
        builder.HasKey(a => a.AppointmentId);
        builder.Ignore(a => a.Id);
        builder.Ignore(a => a.DomainEvents);

        builder.Property(a => a.AppointmentNumber).HasMaxLength(20).IsRequired();
        builder.Property(a => a.PatientId).IsRequired();
        builder.Property(a => a.DoctorId).IsRequired();
        builder.Property(a => a.AppointmentTypeId).IsRequired();
        builder.Property(a => a.AppointmentStatusId).IsRequired();
        builder.Property(a => a.AppointmentDate).IsRequired();
        builder.Property(a => a.StartTime).IsRequired();
        builder.Property(a => a.EndTime).IsRequired();
        builder.Property(a => a.DurationMinutes).IsRequired();
        builder.Property(a => a.ChiefComplaint).HasMaxLength(1000);
        builder.Property(a => a.RoomNumber).HasMaxLength(50);
        builder.Property(a => a.TelemedicineUrl).HasMaxLength(1000);
        builder.Property(a => a.BookedBy).HasMaxLength(256).IsRequired();
        builder.Property(a => a.BookedAt).IsRequired();
        builder.Property(a => a.PatientNotes).HasMaxLength(2000);
        builder.Property(a => a.InternalNotes).HasMaxLength(2000);
        builder.Property(a => a.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(a => a.UpdatedBy).HasMaxLength(256);
        builder.Property(a => a.RowVersion).IsRowVersion();

        builder.HasIndex(a => a.AppointmentNumber).IsUnique();
        builder.HasIndex(a => new { a.DoctorId, a.AppointmentDate });
        builder.HasIndex(a => new { a.PatientId, a.AppointmentDate });

        builder.HasOne(a => a.AppointmentType)
            .WithMany()
            .HasForeignKey(a => a.AppointmentTypeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.AppointmentStatus)
            .WithMany()
            .HasForeignKey(a => a.AppointmentStatusId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.RecurrencePattern)
            .WithMany()
            .HasForeignKey(a => a.RecurrencePatternId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.ParentAppointment)
            .WithMany()
            .HasForeignKey(a => a.ParentAppointmentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(a => !a.IsDeleted);
    }
}
