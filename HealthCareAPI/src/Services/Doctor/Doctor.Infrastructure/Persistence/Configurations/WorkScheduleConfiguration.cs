using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class WorkScheduleConfiguration : IEntityTypeConfiguration<WorkSchedule>
{
    public void Configure(EntityTypeBuilder<WorkSchedule> builder)
    {
        builder.ToTable("WorkSchedule");
        builder.HasKey(ws => ws.WorkScheduleId);
        builder.Ignore(ws => ws.Id);

        builder.Property(ws => ws.ScheduleName).HasMaxLength(200).IsRequired();
        builder.Property(ws => ws.Notes).HasMaxLength(1000);
        builder.Property(ws => ws.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(ws => ws.UpdatedBy).HasMaxLength(256);
        builder.Property(ws => ws.RowVersion).IsRowVersion();

        builder.HasOne(ws => ws.Doctor)
            .WithMany(d => d.WorkSchedules)
            .HasForeignKey(ws => ws.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(ws => !ws.IsDeleted);
    }
}
