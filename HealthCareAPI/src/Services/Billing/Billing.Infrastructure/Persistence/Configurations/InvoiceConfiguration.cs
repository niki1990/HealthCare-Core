using HealthCare.Billing.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace HealthCare.Billing.Infrastructure.Persistence.Configurations;

public class InvoiceConfiguration : IEntityTypeConfiguration<Invoice>
{
    public void Configure(EntityTypeBuilder<Invoice> builder)
    {
        builder.ToTable("Invoice");
        builder.HasKey(i => i.InvoiceId);
        builder.Ignore(i => i.Id);
        builder.Ignore(i => i.DomainEvents);

        builder.Property(i => i.InvoiceNumber).HasMaxLength(30).IsRequired();
        builder.Property(i => i.PatientId).IsRequired();
        builder.Property(i => i.DoctorId).IsRequired();
        builder.Property(i => i.AppointmentId).IsRequired();
        builder.Property(i => i.InvoiceDate).IsRequired();
        builder.Property(i => i.DueDate).IsRequired();
        builder.Property(i => i.SubTotal).HasColumnType("decimal(18,2)");
        builder.Property(i => i.DiscountAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.TaxAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.TotalAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.InsuranceCoveredAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.PatientDueAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.PaidAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.OutstandingAmount).HasColumnType("decimal(18,2)");
        builder.Property(i => i.Status).HasMaxLength(20).IsRequired();
        builder.Property(i => i.CurrencyCode).HasMaxLength(3).IsRequired();
        builder.Property(i => i.Notes).HasMaxLength(2000);
        builder.Property(i => i.VoidedBy).HasMaxLength(256);
        builder.Property(i => i.VoidReason).HasMaxLength(500);
        builder.Property(i => i.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(i => i.UpdatedBy).HasMaxLength(256);
        builder.Property(i => i.RowVersion).IsRowVersion();

        builder.HasIndex(i => i.InvoiceNumber).IsUnique();
        builder.HasIndex(i => i.PatientId);
        builder.HasIndex(i => i.DoctorId);
        builder.HasIndex(i => i.AppointmentId);

        builder.HasOne(i => i.InsuranceClaim)
            .WithOne(ic => ic.Invoice)
            .HasForeignKey<Invoice>(i => i.InsuranceClaimId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasMany(i => i.LineItems)
            .WithOne(li => li.Invoice)
            .HasForeignKey(li => li.InvoiceId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(i => i.Payments)
            .WithOne(p => p.Invoice)
            .HasForeignKey(p => p.InvoiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasMany(i => i.Refunds)
            .WithOne(r => r.Invoice)
            .HasForeignKey(r => r.InvoiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasMany(i => i.PaymentPlans)
            .WithOne(pp => pp.Invoice)
            .HasForeignKey(pp => pp.InvoiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(i => !i.IsDeleted);
    }
}

public class InvoiceLineItemConfiguration : IEntityTypeConfiguration<InvoiceLineItem>
{
    public void Configure(EntityTypeBuilder<InvoiceLineItem> builder)
    {
        builder.ToTable("InvoiceLineItem");
        builder.HasKey(li => li.InvoiceLineItemId);
        builder.Ignore(li => li.Id);

        builder.Property(li => li.Description).HasMaxLength(500).IsRequired();
        builder.Property(li => li.Quantity).HasColumnType("decimal(18,2)");
        builder.Property(li => li.UnitPrice).HasColumnType("decimal(18,2)");
        builder.Property(li => li.DiscountPercent).HasColumnType("decimal(18,2)");
        builder.Property(li => li.DiscountAmount).HasColumnType("decimal(18,2)");
        builder.Property(li => li.TaxAmount).HasColumnType("decimal(18,2)");
        builder.Property(li => li.LineTotal).HasColumnType("decimal(18,2)");
        builder.Property(li => li.Notes).HasMaxLength(500);
        builder.Property(li => li.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(li => li.UpdatedBy).HasMaxLength(256);
        builder.Property(li => li.RowVersion).IsRowVersion();

        builder.HasOne(li => li.ServiceCode)
            .WithMany(sc => sc.InvoiceLineItems)
            .HasForeignKey(li => li.ServiceCodeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(li => li.TaxRate)
            .WithMany(tr => tr.InvoiceLineItems)
            .HasForeignKey(li => li.TaxRateId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasQueryFilter(li => !li.IsDeleted);
    }
}

public class PaymentConfiguration : IEntityTypeConfiguration<Payment>
{
    public void Configure(EntityTypeBuilder<Payment> builder)
    {
        builder.ToTable("Payment");
        builder.HasKey(p => p.PaymentId);
        builder.Ignore(p => p.Id);

        builder.Property(p => p.PaymentNumber).HasMaxLength(30).IsRequired();
        builder.Property(p => p.PatientId).IsRequired();
        builder.Property(p => p.PaymentDate).IsRequired();
        builder.Property(p => p.Amount).HasColumnType("decimal(18,2)");
        builder.Property(p => p.CurrencyCode).HasMaxLength(3).IsRequired();
        builder.Property(p => p.TransactionReference).HasMaxLength(200);
        builder.Property(p => p.PayerType).HasMaxLength(20).IsRequired();
        builder.Property(p => p.Status).HasMaxLength(20).IsRequired();
        builder.Property(p => p.GatewayResponse);
        builder.Property(p => p.Notes).HasMaxLength(1000);
        builder.Property(p => p.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(p => p.UpdatedBy).HasMaxLength(256);
        builder.Property(p => p.RowVersion).IsRowVersion();

        builder.HasIndex(p => p.PaymentNumber).IsUnique();
        builder.HasIndex(p => p.PatientId);

        builder.HasOne(p => p.PaymentMethod)
            .WithMany(pm => pm.Payments)
            .HasForeignKey(p => p.PaymentMethodId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasMany(p => p.Refunds)
            .WithOne(r => r.Payment)
            .HasForeignKey(r => r.PaymentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(p => !p.IsDeleted);
    }
}

public class PaymentMethodConfiguration : IEntityTypeConfiguration<PaymentMethod>
{
    public void Configure(EntityTypeBuilder<PaymentMethod> builder)
    {
        builder.ToTable("PaymentMethod");
        builder.HasKey(pm => pm.PaymentMethodId);
        builder.Ignore(pm => pm.Id);

        builder.Property(pm => pm.MethodCode).HasMaxLength(30).IsRequired();
        builder.Property(pm => pm.MethodName).HasMaxLength(100).IsRequired();
        builder.Property(pm => pm.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(pm => pm.UpdatedBy).HasMaxLength(256);
        builder.Property(pm => pm.RowVersion).IsRowVersion();

        builder.HasIndex(pm => pm.MethodCode).IsUnique();

        builder.HasQueryFilter(pm => !pm.IsDeleted);
    }
}

public class PaymentPlanConfiguration : IEntityTypeConfiguration<PaymentPlan>
{
    public void Configure(EntityTypeBuilder<PaymentPlan> builder)
    {
        builder.ToTable("PaymentPlan");
        builder.HasKey(pp => pp.PaymentPlanId);
        builder.Ignore(pp => pp.Id);

        builder.Property(pp => pp.PlanNumber).HasMaxLength(30).IsRequired();
        builder.Property(pp => pp.PatientId).IsRequired();
        builder.Property(pp => pp.TotalAmount).HasColumnType("decimal(18,2)");
        builder.Property(pp => pp.InstallmentAmount).HasColumnType("decimal(18,2)");
        builder.Property(pp => pp.InterestRate).HasColumnType("decimal(18,2)");
        builder.Property(pp => pp.PaidAmount).HasColumnType("decimal(18,2)");
        builder.Property(pp => pp.Status).HasMaxLength(20).IsRequired();
        builder.Property(pp => pp.Notes).HasMaxLength(1000);
        builder.Property(pp => pp.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(pp => pp.UpdatedBy).HasMaxLength(256);
        builder.Property(pp => pp.RowVersion).IsRowVersion();

        builder.HasIndex(pp => pp.PlanNumber).IsUnique();
        builder.HasIndex(pp => pp.PatientId);

        builder.HasQueryFilter(pp => !pp.IsDeleted);
    }
}

public class RefundConfiguration : IEntityTypeConfiguration<Refund>
{
    public void Configure(EntityTypeBuilder<Refund> builder)
    {
        builder.ToTable("Refund");
        builder.HasKey(r => r.RefundId);
        builder.Ignore(r => r.Id);

        builder.Property(r => r.RefundNumber).HasMaxLength(30).IsRequired();
        builder.Property(r => r.RefundDate).IsRequired();
        builder.Property(r => r.Amount).HasColumnType("decimal(18,2)");
        builder.Property(r => r.Reason).HasMaxLength(1000).IsRequired();
        builder.Property(r => r.Status).HasMaxLength(20).IsRequired();
        builder.Property(r => r.ProcessedBy).HasMaxLength(256);
        builder.Property(r => r.TransactionReference).HasMaxLength(200);
        builder.Property(r => r.Notes).HasMaxLength(1000);
        builder.Property(r => r.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(r => r.UpdatedBy).HasMaxLength(256);
        builder.Property(r => r.RowVersion).IsRowVersion();

        builder.HasIndex(r => r.RefundNumber).IsUnique();

        builder.HasQueryFilter(r => !r.IsDeleted);
    }
}

public class InsuranceClaimConfiguration : IEntityTypeConfiguration<InsuranceClaim>
{
    public void Configure(EntityTypeBuilder<InsuranceClaim> builder)
    {
        builder.ToTable("InsuranceClaim");
        builder.HasKey(ic => ic.InsuranceClaimId);
        builder.Ignore(ic => ic.Id);

        builder.Property(ic => ic.ClaimNumber).HasMaxLength(50).IsRequired();
        builder.Property(ic => ic.PatientId).IsRequired();
        builder.Property(ic => ic.InsuranceProviderCode).HasMaxLength(50).IsRequired();
        builder.Property(ic => ic.PolicyNumber).HasMaxLength(100).IsRequired();
        builder.Property(ic => ic.AppointmentId).IsRequired();
        builder.Property(ic => ic.ClaimDate).IsRequired();
        builder.Property(ic => ic.TotalBilledAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.AllowedAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.CopayAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.DeductibleAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.CoInsuranceAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.InsurancePaidAmount).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.PatientResponsibility).HasColumnType("decimal(18,2)");
        builder.Property(ic => ic.Status).HasMaxLength(30).IsRequired();
        builder.Property(ic => ic.DenialReason).HasMaxLength(1000);
        builder.Property(ic => ic.AuthorizationNumber).HasMaxLength(100);
        builder.Property(ic => ic.Notes).HasMaxLength(2000);
        builder.Property(ic => ic.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(ic => ic.UpdatedBy).HasMaxLength(256);
        builder.Property(ic => ic.RowVersion).IsRowVersion();

        builder.HasIndex(ic => ic.ClaimNumber).IsUnique();
        builder.HasIndex(ic => ic.PatientId);
        builder.HasIndex(ic => ic.AppointmentId);

        builder.HasMany(ic => ic.LineItems)
            .WithOne(li => li.InsuranceClaim)
            .HasForeignKey(li => li.InsuranceClaimId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasQueryFilter(ic => !ic.IsDeleted);
    }
}

public class InsuranceClaimLineItemConfiguration : IEntityTypeConfiguration<InsuranceClaimLineItem>
{
    public void Configure(EntityTypeBuilder<InsuranceClaimLineItem> builder)
    {
        builder.ToTable("InsuranceClaimLineItem");
        builder.HasKey(icl => icl.InsuranceClaimLineItemId);
        builder.Ignore(icl => icl.Id);

        builder.Property(icl => icl.BilledAmount).HasColumnType("decimal(18,2)");
        builder.Property(icl => icl.AllowedAmount).HasColumnType("decimal(18,2)");
        builder.Property(icl => icl.PaidAmount).HasColumnType("decimal(18,2)");
        builder.Property(icl => icl.AdjustmentAmount).HasColumnType("decimal(18,2)");
        builder.Property(icl => icl.DenialCode).HasMaxLength(20);
        builder.Property(icl => icl.DenialReason).HasMaxLength(500);
        builder.Property(icl => icl.Status).HasMaxLength(30).IsRequired();
        builder.Property(icl => icl.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(icl => icl.UpdatedBy).HasMaxLength(256);
        builder.Property(icl => icl.RowVersion).IsRowVersion();

        builder.HasOne(icl => icl.InvoiceLineItem)
            .WithMany(ili => ili.InsuranceClaimLineItems)
            .HasForeignKey(icl => icl.InvoiceLineItemId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasQueryFilter(icl => !icl.IsDeleted);
    }
}

public class ServiceCodeConfiguration : IEntityTypeConfiguration<ServiceCode>
{
    public void Configure(EntityTypeBuilder<ServiceCode> builder)
    {
        builder.ToTable("ServiceCode");
        builder.HasKey(sc => sc.ServiceCodeId);
        builder.Ignore(sc => sc.Id);

        builder.Property(sc => sc.Code).HasMaxLength(20).IsRequired();
        builder.Property(sc => sc.CodeType).HasMaxLength(20).IsRequired();
        builder.Property(sc => sc.Description).HasMaxLength(500).IsRequired();
        builder.Property(sc => sc.Category).HasMaxLength(100);
        builder.Property(sc => sc.UnitPrice).HasColumnType("decimal(18,2)");
        builder.Property(sc => sc.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(sc => sc.UpdatedBy).HasMaxLength(256);
        builder.Property(sc => sc.RowVersion).IsRowVersion();

        builder.HasIndex(sc => sc.Code).IsUnique();

        builder.HasQueryFilter(sc => !sc.IsDeleted);
    }
}

public class TaxRateConfiguration : IEntityTypeConfiguration<TaxRate>
{
    public void Configure(EntityTypeBuilder<TaxRate> builder)
    {
        builder.ToTable("TaxRate");
        builder.HasKey(tr => tr.TaxRateId);
        builder.Ignore(tr => tr.Id);

        builder.Property(tr => tr.TaxCode).HasMaxLength(20).IsRequired();
        builder.Property(tr => tr.TaxName).HasMaxLength(100).IsRequired();
        builder.Property(tr => tr.Rate).HasColumnType("decimal(18,2)");
        builder.Property(tr => tr.Jurisdiction).HasMaxLength(100);
        builder.Property(tr => tr.EffectiveFrom).IsRequired();
        builder.Property(tr => tr.CreatedBy).HasMaxLength(256).IsRequired();
        builder.Property(tr => tr.UpdatedBy).HasMaxLength(256);
        builder.Property(tr => tr.RowVersion).IsRowVersion();

        builder.HasIndex(tr => tr.TaxCode).IsUnique();

        builder.HasQueryFilter(tr => !tr.IsDeleted);
    }
}
