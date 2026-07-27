using System.Diagnostics;
using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.SharedKernel.Audit;

/// <summary>
/// Middleware that automatically logs every API request/response to AuditDB.
/// Captures: user identity, IP, timing, status code, correlation ID.
/// </summary>
public sealed class ApiAccessLoggingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly Guid _serviceId;

    public ApiAccessLoggingMiddleware(RequestDelegate next, Guid serviceId)
    {
        _next = next;
        _serviceId = serviceId;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        // Skip health check endpoints
        if (context.Request.Path.StartsWithSegments("/health"))
        {
            await _next(context);
            return;
        }

        var stopwatch = Stopwatch.StartNew();
        var requestedAt = DateTime.UtcNow;
        string? errorMessage = null;

        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            errorMessage = ex.Message;
            throw;
        }
        finally
        {
            stopwatch.Stop();

            var auditLogger = context.RequestServices.GetService<IAuditLogger>();
            if (auditLogger is not null)
            {
                var userId = context.User?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
                var username = context.User?.FindFirst(ClaimTypes.Name)?.Value;
                var correlationId = context.Items["CorrelationId"]?.ToString();

                var entry = new ApiAccessEntry(
                    AuditServiceId: _serviceId,
                    HttpMethod: context.Request.Method,
                    Endpoint: context.Request.Path.Value ?? "/",
                    QueryString: context.Request.QueryString.HasValue ? context.Request.QueryString.Value : null,
                    UserId: userId,
                    Username: username,
                    IpAddress: context.Connection.RemoteIpAddress?.ToString(),
                    UserAgent: context.Request.Headers.UserAgent.ToString(),
                    CorrelationId: correlationId,
                    RequestedAt: requestedAt,
                    ResponseAt: DateTime.UtcNow,
                    DurationMs: (int)stopwatch.ElapsedMilliseconds,
                    HttpStatusCode: context.Response.StatusCode,
                    IsSuccessful: context.Response.StatusCode < 400,
                    ErrorMessage: errorMessage);

                // Fire-and-forget to avoid delaying the response
                _ = Task.Run(() => auditLogger.LogApiAccessAsync(entry));
            }
        }
    }
}
