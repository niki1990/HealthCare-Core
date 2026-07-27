using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class WorkScheduleDayConfiguration : IEntityTypeConfiguration<WorkScheduleDay>
{
    public void Configure(EntityTypeBuilder<WorkScheduleDay> builder)
    {
        builder.ToTable("WorkScheduleDay");
        builder.HasKey(wsd => wsd.WorkScheduleDayId);
        builder.Ignore(wsd => wsd.Id);

        builder.Property(wsd => wsd.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(wsd => wsd.UpdatedBy).HasMaxLength(256);
        builder.Property(wsd => wsd.RowVersion).IsRowVersion();

        builder.HasOne(wsd => wsd.WorkSchedule)
            .WithMany(ws => ws.WorkScheduleDays)
            .HasForeignKey(wsd => wsd.WorkScheduleId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(wsd => !wsd.IsDeleted);
    }
}
