using Microsoft.AspNetCore.Builder;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// Extension methods to register audit logging infrastructure in any microservice.
/// Call AddAuditLogging() in DI setup and UseApiAccessLogging() in the middleware pipeline.
/// </summary>
public static class AuditExtensions
{
    /// <summary>
    /// Registers the AuditDbContext, AuditLogger, and EF interceptor.
    /// Requires "ConnectionStrings:AuditDb" in configuration.
    /// </summary>
    public static IServiceCollection AddAuditLogging(
        this IServiceCollection services,
        IConfiguration configuration,
        AuditServiceConfig auditConfig)
    {
        services.AddSingleton(auditConfig);

        services.AddDbContext<AuditDbContext>(options =>
            options.UseSqlServer(configuration.GetConnectionString("AuditDb")));

        services.AddScoped<IAuditLogger, AuditLogger>();

        // Register the interceptor so it can be added to service DbContexts
        services.AddSingleton<AuditInterceptor>(sp =>
            new AuditInterceptor(sp, auditConfig));

        return services;
    }

    /// <summary>
    /// Adds API access logging middleware to the pipeline.
    /// Logs every request to AuditDB.ApiAccessLog table.
    /// </summary>
    public static IApplicationBuilder UseApiAccessLogging(
        this IApplicationBuilder app, Guid serviceId)
    {
        return app.UseMiddleware<ApiAccessLoggingMiddleware>(serviceId);
    }
}
