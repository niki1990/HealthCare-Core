using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that enables maintenance mode via configuration.
/// When "MaintenanceMode:Enabled" is true, all requests return 503 Service Unavailable.
/// Health check endpoints are excluded so monitoring can detect the maintenance state.
/// 
/// Toggle in appsettings or environment variable without redeployment.
/// </summary>
public sealed class MaintenanceModeMiddleware
{
    private readonly RequestDelegate _next;
    private readonly IConfiguration _configuration;

    public MaintenanceModeMiddleware(RequestDelegate next, IConfiguration configuration)
    {
        _next = next;
        _configuration = configuration;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var isMaintenanceMode = _configuration.GetValue<bool>("MaintenanceMode:Enabled");

        if (isMaintenanceMode && !IsHealthCheckEndpoint(context.Request.Path))
        {
            var message = _configuration["MaintenanceMode:Message"]
                ?? "Service is under maintenance. Please try again later.";

            var estimatedEnd = _configuration["MaintenanceMode:EstimatedEnd"];

            context.Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            context.Response.Headers["Retry-After"] = "300"; // 5 minutes
            await context.Response.WriteAsJsonAsync(new
            {
                status = 503,
                title = "Service Unavailable",
                detail = message,
                estimatedEnd
            });
            return;
        }

        await _next(context);
    }

    private static bool IsHealthCheckEndpoint(PathString path)
        => path.StartsWithSegments("/health");
}
