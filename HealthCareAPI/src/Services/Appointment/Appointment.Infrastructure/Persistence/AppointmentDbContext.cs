using HealthCare.Appointment.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Appointment.Infrastructure.Persistence;

public class AppointmentDbContext : DbContext
{
    public AppointmentDbContext(DbContextOptions<AppointmentDbContext> options) : base(options) { }

    public DbSet<Domain.Entities.Appointment> Appointments => Set<Domain.Entities.Appointment>();
    public DbSet<AppointmentType> AppointmentTypes => Set<AppointmentType>();
    public DbSet<AppointmentStatus> AppointmentStatuses => Set<AppointmentStatus>();
    public DbSet<AppointmentStatusHistory> AppointmentStatusHistories => Set<AppointmentStatusHistory>();
    public DbSet<AppointmentCancellation> AppointmentCancellations => Set<AppointmentCancellation>();
    public DbSet<CancellationReason> CancellationReasons => Set<CancellationReason>();
    public DbSet<AppointmentCheckIn> AppointmentCheckIns => Set<AppointmentCheckIn>();
    public DbSet<AppointmentReschedule> AppointmentReschedules => Set<AppointmentReschedule>();
    public DbSet<AppointmentDocument> AppointmentDocuments => Set<AppointmentDocument>();
    public DbSet<ClinicalNote> ClinicalNotes => Set<ClinicalNote>();
    public DbSet<Prescription> Prescriptions => Set<Prescription>();
    public DbSet<RecurrencePattern> RecurrencePatterns => Set<RecurrencePattern>();
    public DbSet<WaitingList> WaitingLists => Set<WaitingList>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppointmentDbContext).Assembly);

        // Map to singular table names matching the database schema
        modelBuilder.Entity<AppointmentType>().ToTable("AppointmentType");
        modelBuilder.Entity<AppointmentStatus>().ToTable("AppointmentStatus");
        modelBuilder.Entity<AppointmentStatusHistory>().ToTable("AppointmentStatusHistory");
        modelBuilder.Entity<AppointmentCancellation>().ToTable("AppointmentCancellation");
        modelBuilder.Entity<CancellationReason>().ToTable("CancellationReason");
        modelBuilder.Entity<AppointmentCheckIn>().ToTable("AppointmentCheckIn");
        modelBuilder.Entity<AppointmentReschedule>().ToTable("AppointmentReschedule");
        modelBuilder.Entity<AppointmentDocument>().ToTable("AppointmentDocument");
        modelBuilder.Entity<ClinicalNote>().ToTable("ClinicalNote");
        modelBuilder.Entity<Prescription>().ToTable("Prescription");
        modelBuilder.Entity<RecurrencePattern>().ToTable("RecurrencePattern");
        modelBuilder.Entity<WaitingList>().ToTable("WaitingList");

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
