using HealthCare.Billing.Domain.Interfaces;
using HealthCare.Billing.Infrastructure.Persistence;
using HealthCare.Billing.Infrastructure.Repositories;
using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.Billing.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddBillingInfrastructure(
        this IServiceCollection services, IConfiguration configuration)
    {
        services.AddDbContext<BillingDbContext>(options =>
            options.UseSqlServer(
                configuration.GetConnectionString("DefaultConnection"),
                b => b.MigrationsAssembly(typeof(BillingDbContext).Assembly.FullName)));

        services.AddScoped<IUnitOfWork, BillingUnitOfWork>();
        services.AddScoped<IInvoiceRepository, InvoiceRepository>();

        return services;
    }
}
