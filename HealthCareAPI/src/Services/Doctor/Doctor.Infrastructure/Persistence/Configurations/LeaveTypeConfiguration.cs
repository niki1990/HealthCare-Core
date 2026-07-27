using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Doctor.Infrastructure.Persistence.Configurations;

public class LeaveTypeConfiguration : IEntityTypeConfiguration<LeaveType>
{
    public void Configure(EntityTypeBuilder<LeaveType> builder)
    {
        builder.ToTable("LeaveType");
        builder.HasKey(lt => lt.LeaveTypeId);
        builder.Ignore(lt => lt.Id);

        builder.Property(lt => lt.TypeCode).HasMaxLength(20).IsRequired();
        builder.Property(lt => lt.TypeName).HasMaxLength(100).IsRequired();
        builder.Property(lt => lt.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(lt => lt.UpdatedBy).HasMaxLength(256);
        builder.Property(lt => lt.RowVersion).IsRowVersion();

        builder.HasIndex(lt => lt.TypeCode).IsUnique();

        builder.HasQueryFilter(lt => !lt.IsDeleted);
    }
}
