using HealthCare.Doctor.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Doctor.Infrastructure.Persistence;

public class DoctorDbContext : DbContext
{
    public DoctorDbContext(DbContextOptions<DoctorDbContext> options) : base(options) { }

    public DbSet<Domain.Entities.Doctor> Doctors => Set<Domain.Entities.Doctor>();
    public DbSet<Department> Departments => Set<Department>();
    public DbSet<Specialty> Specialties => Set<Specialty>();
    public DbSet<DoctorSpecialty> DoctorSpecialties => Set<DoctorSpecialty>();
    public DbSet<DoctorQualification> DoctorQualifications => Set<DoctorQualification>();
    public DbSet<QualificationType> QualificationTypes => Set<QualificationType>();
    public DbSet<WorkSchedule> WorkSchedules => Set<WorkSchedule>();
    public DbSet<WorkScheduleDay> WorkScheduleDays => Set<WorkScheduleDay>();
    public DbSet<AvailabilitySlot> AvailabilitySlots => Set<AvailabilitySlot>();
    public DbSet<DoctorLeave> DoctorLeaves => Set<DoctorLeave>();
    public DbSet<LeaveType> LeaveTypes => Set<LeaveType>();
    public DbSet<DoctorRating> DoctorRatings => Set<DoctorRating>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(DoctorDbContext).Assembly);

        // Map to singular table names matching the database schema
        modelBuilder.Entity<Department>().ToTable("Department");
        modelBuilder.Entity<Specialty>().ToTable("Specialty");
        modelBuilder.Entity<DoctorSpecialty>().ToTable("DoctorSpecialty");
        modelBuilder.Entity<DoctorQualification>().ToTable("DoctorQualification");
        modelBuilder.Entity<QualificationType>().ToTable("QualificationType");
        modelBuilder.Entity<WorkSchedule>().ToTable("WorkSchedule");
        modelBuilder.Entity<WorkScheduleDay>().ToTable("WorkScheduleDay");
        modelBuilder.Entity<AvailabilitySlot>().ToTable("AvailabilitySlot");
        modelBuilder.Entity<DoctorLeave>().ToTable("DoctorLeave");
        modelBuilder.Entity<LeaveType>().ToTable("LeaveType");
        modelBuilder.Entity<DoctorRating>().ToTable("DoctorRating");

        // Ignore BaseEntity.Id property - tables use their own primary keys
        foreach (var entityType in modelBuilder.Model.GetEntityTypes())
        {
            var idProperty = entityType.FindProperty("Id");
            if (idProperty != null && entityType.FindProperty(entityType.ClrType.Name + "Id") != null)
            {
                modelBuilder.Entity(entityType.ClrType).Ignore("Id");
            }
        }

        base.OnModelCreating(modelBuilder);
    }
}
