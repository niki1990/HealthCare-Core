using HealthCare.Appointment.Domain.Interfaces;
using HealthCare.Appointment.Infrastructure.Persistence;
using HealthCare.Appointment.Infrastructure.Repositories;
using HealthCare.SharedKernel.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.Appointment.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddAppointmentInfrastructure(
        this IServiceCollection services, IConfiguration configuration)
    {
        services.AddDbContext<AppointmentDbContext>(options =>
            options.UseSqlServer(
                configuration.GetConnectionString("DefaultConnection"),
                b => b.MigrationsAssembly(typeof(AppointmentDbContext).Assembly.FullName)));

        services.AddScoped<IUnitOfWork, AppointmentUnitOfWork>();
        services.AddScoped<IAppointmentRepository, AppointmentRepository>();

        return services;
    }
}
