using HealthCare.Doctor.Domain.Interfaces;
using HealthCare.Doctor.Infrastructure.Persistence;
using HealthCare.Doctor.Infrastructure.Repositories;
using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.Doctor.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddDoctorInfrastructure(
        this IServiceCollection services, IConfiguration configuration)
    {
        services.AddDbContext<DoctorDbContext>(options =>
            options.UseSqlServer(
                configuration.GetConnectionString("DefaultConnection"),
                b => b.MigrationsAssembly(typeof(DoctorDbContext).Assembly.FullName)));

        services.AddScoped<IUnitOfWork, DoctorUnitOfWork>();
        services.AddScoped<IDoctorRepository, DoctorRepository>();

        return services;
    }
}
