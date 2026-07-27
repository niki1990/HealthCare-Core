using HealthCare.Patient.Domain.Interfaces;
using HealthCare.Patient.Infrastructure.Persistence;
using HealthCare.Patient.Infrastructure.Repositories;
using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.Patient.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddPatientInfrastructure(
        this IServiceCollection services, IConfiguration configuration)
    {
        services.AddDbContext<PatientDbContext>(options =>
            options.UseSqlServer(
                configuration.GetConnectionString("DefaultConnection"),
                b => b.MigrationsAssembly(typeof(PatientDbContext).Assembly.FullName)));

        services.AddScoped<IUnitOfWork, PatientUnitOfWork>();
        services.AddScoped<IPatientRepository, PatientRepository>();

        return services;
    }
}
