using HealthCare.SharedKernel.Infrastructure.Middleware;
using Microsoft.AspNetCore.Builder;

namespace HealthCare.SharedKernel.Infrastructure.Extensions;

/// <summary>
/// Extension methods for registering shared middleware in the HTTP pipeline.
/// </summary>
public static class MiddlewareExtensions
{
    /// <summary>
    /// Adds the correlation ID middleware to the pipeline.
    /// Propagates or generates X-Correlation-Id for distributed tracing.
    /// </summary>
    public static IApplicationBuilder UseCorrelationId(this IApplicationBuilder app)
        => app.UseMiddleware<CorrelationIdMiddleware>();

    /// <summary>
    /// Adds the global exception handler middleware.
    /// Catches unhandled exceptions and returns RFC 7807 Problem Details.
    /// </summary>
    public static IApplicationBuilder UseGlobalExceptionHandler(this IApplicationBuilder app)
        => app.UseMiddleware<GlobalExceptionHandlerMiddleware>();

    /// <summary>
    /// Adds request timing middleware.
    /// Sets X-Response-Time header and logs slow requests (>500ms).
    /// </summary>
    public static IApplicationBuilder UseRequestTiming(this IApplicationBuilder app)
        => app.UseMiddleware<RequestTimingMiddleware>();

    /// <summary>
    /// Adds request body size limit enforcement.
    /// Returns 413 if Content-Length exceeds the limit.
    /// </summary>
    public static IApplicationBuilder UseRequestSizeLimit(this IApplicationBuilder app, long maxBytes = 10 * 1024 * 1024)
        => app.UseMiddleware<RequestSizeLimitMiddleware>(maxBytes);

    /// <summary>
    /// Adds idempotency support for POST/PUT/PATCH requests.
    /// Clients send X-Idempotency-Key header; duplicate requests return cached response.
    /// </summary>
    public static IApplicationBuilder UseIdempotency(this IApplicationBuilder app)
        => app.UseMiddleware<IdempotencyMiddleware>();

    /// <summary>
    /// Adds user context enrichment for structured logging.
    /// Injects UserId, Username, Roles into every log entry scope.
    /// Must be placed AFTER UseAuthentication().
    /// </summary>
    public static IApplicationBuilder UseRequestLoggingContext(this IApplicationBuilder app)
        => app.UseMiddleware<RequestLoggingContextMiddleware>();

    /// <summary>
    /// Adds maintenance mode support.
    /// Returns 503 when MaintenanceMode:Enabled is true in config.
    /// </summary>
    public static IApplicationBuilder UseMaintenanceMode(this IApplicationBuilder app)
        => app.UseMiddleware<MaintenanceModeMiddleware>();

    /// <summary>
    /// Adds API version/service name headers to every response.
    /// Sets X-Service-Name and X-Api-Version headers.
    /// </summary>
    public static IApplicationBuilder UseApiVersionHeader(this IApplicationBuilder app, string serviceName)
        => app.UseMiddleware<ApiVersionHeaderMiddleware>(serviceName);
}
