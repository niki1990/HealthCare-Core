using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.IdentityModel.Tokens;

namespace HealthCare.SharedKernel.Infrastructure.Extensions;

/// <summary>
/// Shared service registration extensions for all microservices.
/// </summary>
public static class ServiceCollectionExtensions
{
    /// <summary>
    /// Adds JWT Bearer authentication shared across all services.
    /// </summary>
    public static IServiceCollection AddSharedAuthentication(
        this IServiceCollection services, IConfiguration configuration)
    {
        services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
            .AddJwtBearer(options =>
            {
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidateAudience = true,
                    ValidateLifetime = true,
                    ValidateIssuerSigningKey = true,
                    ValidIssuer = configuration["Jwt:Issuer"],
                    ValidAudience = configuration["Jwt:Audience"],
                    IssuerSigningKey = new SymmetricSecurityKey(
                        Encoding.UTF8.GetBytes(
                            configuration["Jwt:Key"]
                            ?? throw new InvalidOperationException("JWT Key not configured")))
                };
            });

        services.AddAuthorization();
        return services;
    }

    /// <summary>
    /// Adds a basic self health check for liveness. Services should add their own
    /// infrastructure health checks (SQL, Redis, etc.) via their own AddHealthChecks calls.
    /// </summary>
    public static IHealthChecksBuilder AddSharedHealthChecks(
        this IServiceCollection services)
    {
        return services.AddHealthChecks()
            .AddCheck("self", () => HealthCheckResult.Healthy(), tags: ["live"]);
    }
}
