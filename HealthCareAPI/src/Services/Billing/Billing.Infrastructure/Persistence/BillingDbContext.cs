using HealthCare.Billing.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace HealthCare.Billing.Infrastructure.Persistence;

public class BillingDbContext : DbContext
{
    public BillingDbContext(DbContextOptions<BillingDbContext> options) : base(options) { }

    public DbSet<Invoice> Invoices => Set<Invoice>();
    public DbSet<InvoiceLineItem> InvoiceLineItems => Set<InvoiceLineItem>();
    public DbSet<Payment> Payments => Set<Payment>();
    public DbSet<PaymentMethod> PaymentMethods => Set<PaymentMethod>();
    public DbSet<PaymentPlan> PaymentPlans => Set<PaymentPlan>();
    public DbSet<Refund> Refunds => Set<Refund>();
    public DbSet<InsuranceClaim> InsuranceClaims => Set<InsuranceClaim>();
    public DbSet<InsuranceClaimLineItem> InsuranceClaimLineItems => Set<InsuranceClaimLineItem>();
    public DbSet<ServiceCode> ServiceCodes => Set<ServiceCode>();
    public DbSet<TaxRate> TaxRates => Set<TaxRate>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(BillingDbContext).Assembly);

        // Map to singular table names matching the database schema
        modelBuilder.Entity<Invoice>().ToTable("Invoice");
        modelBuilder.Entity<InvoiceLineItem>().ToTable("InvoiceLineItem");
        modelBuilder.Entity<Payment>().ToTable("Payment");
        modelBuilder.Entity<PaymentMethod>().ToTable("PaymentMethod");
        modelBuilder.Entity<PaymentPlan>().ToTable("PaymentPlan");
        modelBuilder.Entity<Refund>().ToTable("Refund");
        modelBuilder.Entity<InsuranceClaim>().ToTable("InsuranceClaim");
        modelBuilder.Entity<InsuranceClaimLineItem>().ToTable("InsuranceClaimLineItem");
        modelBuilder.Entity<ServiceCode>().ToTable("ServiceCode");
        modelBuilder.Entity<TaxRate>().ToTable("TaxRate");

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
