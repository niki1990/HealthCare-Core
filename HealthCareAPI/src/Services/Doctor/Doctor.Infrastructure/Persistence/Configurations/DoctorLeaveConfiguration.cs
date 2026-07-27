using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class DoctorLeaveConfiguration : IEntityTypeConfiguration<DoctorLeave>
{
    public void Configure(EntityTypeBuilder<DoctorLeave> builder)
    {
        builder.ToTable("DoctorLeave");
        builder.HasKey(dl => dl.DoctorLeaveId);
        builder.Ignore(dl => dl.Id);

        builder.Property(dl => dl.Reason).HasMaxLength(1000);
        builder.Property(dl => dl.Status).HasMaxLength(20).IsRequired();
        builder.Property(dl => dl.ApprovedBy).HasMaxLength(256);
        builder.Property(dl => dl.Notes).HasMaxLength(2000);
        builder.Property(dl => dl.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(dl => dl.UpdatedBy).HasMaxLength(256);
        builder.Property(dl => dl.RowVersion).IsRowVersion();

        builder.HasOne(dl => dl.Doctor)
            .WithMany(d => d.DoctorLeaves)
            .HasForeignKey(dl => dl.DoctorId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(dl => dl.LeaveType)
            .WithMany(lt => lt.DoctorLeaves)
            .HasForeignKey(dl => dl.LeaveTypeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(dl => !dl.IsDeleted);
    }
}
