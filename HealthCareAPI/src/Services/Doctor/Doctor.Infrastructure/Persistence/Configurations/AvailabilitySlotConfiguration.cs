using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class AvailabilitySlotConfiguration : IEntityTypeConfiguration<AvailabilitySlot>
{
    public void Configure(EntityTypeBuilder<AvailabilitySlot> builder)
    {
        builder.ToTable("AvailabilitySlot");
        builder.HasKey(a => a.AvailabilitySlotId);
        builder.Ignore(a => a.Id);

        builder.Property(a => a.SlotStatus).HasMaxLength(20).IsRequired();
        builder.Property(a => a.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(a => a.UpdatedBy).HasMaxLength(256);
        builder.Property(a => a.RowVersion).IsRowVersion();

        builder.HasOne(a => a.Doctor)
            .WithMany(d => d.AvailabilitySlots)
            .HasForeignKey(a => a.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(a => a.WorkSchedule)
            .WithMany(ws => ws.AvailabilitySlots)
            .HasForeignKey(a => a.WorkScheduleId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(a => !a.IsDeleted);
    }
}
