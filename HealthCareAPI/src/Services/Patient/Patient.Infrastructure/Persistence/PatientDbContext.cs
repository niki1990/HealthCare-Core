using HealthCare.Patient.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Patient.Infrastructure.Persistence;

public class PatientDbContext : DbContext
{
    public PatientDbContext(DbContextOptions<PatientDbContext> options) : base(options) { }

    public DbSet<Domain.Entities.Patient> Patients => Set<Domain.Entities.Patient>();
    public DbSet<Gender> Genders => Set<Gender>();
    public DbSet<BloodType> BloodTypes => Set<BloodType>();
    public DbSet<MaritalStatus> MaritalStatuses => Set<MaritalStatus>();
    public DbSet<EmergencyContact> EmergencyContacts => Set<EmergencyContact>();
    public DbSet<MedicalHistory> MedicalHistories => Set<MedicalHistory>();
    public DbSet<PatientAllergy> PatientAllergies => Set<PatientAllergy>();
    public DbSet<AllergyType> AllergyTypes => Set<AllergyType>();
    public DbSet<AllergySeverity> AllergySeverities => Set<AllergySeverity>();
    public DbSet<PatientMedication> PatientMedications => Set<PatientMedication>();
    public DbSet<Medication> Medications => Set<Medication>();
    public DbSet<VitalSign> VitalSigns => Set<VitalSign>();
    public DbSet<PatientDocument> PatientDocuments => Set<PatientDocument>();
    public DbSet<PatientInsurance> PatientInsurances => Set<PatientInsurance>();
    public DbSet<InsuranceProvider> InsuranceProviders => Set<InsuranceProvider>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(PatientDbContext).Assembly);

        // Map to singular table names matching the database schema
        modelBuilder.Entity<Gender>().ToTable("Gender");
        modelBuilder.Entity<BloodType>().ToTable("BloodType");
        modelBuilder.Entity<MaritalStatus>().ToTable("MaritalStatus");
        modelBuilder.Entity<EmergencyContact>().ToTable("EmergencyContact");
        modelBuilder.Entity<MedicalHistory>().ToTable("MedicalHistory");
        modelBuilder.Entity<PatientAllergy>().ToTable("PatientAllergy");
        modelBuilder.Entity<AllergyType>().ToTable("AllergyType");
        modelBuilder.Entity<AllergySeverity>().ToTable("AllergySeverity");
        modelBuilder.Entity<PatientMedication>().ToTable("PatientMedication");
        modelBuilder.Entity<Medication>().ToTable("Medication");
        modelBuilder.Entity<VitalSign>().ToTable("VitalSign");
        modelBuilder.Entity<PatientDocument>().ToTable("PatientDocument");
        modelBuilder.Entity<PatientInsurance>().ToTable("PatientInsurance");
        modelBuilder.Entity<InsuranceProvider>().ToTable("InsuranceProvider");

        // Ignore BaseEntity.Id property - tables use their own primary keys (GenderId, etc.)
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
