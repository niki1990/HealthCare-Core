using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that enriches the logging scope with user context from JWT claims.
/// Every log entry within the request will include UserId, Username, and Roles
/// for easier debugging and tracing in production.
/// </summary>
public sealed class RequestLoggingContextMiddleware
{
    private readonly RequestDelegate _next;

    public RequestLoggingContextMiddleware(RequestDelegate next)
    {
        _next = next;
    }

    public async Task InvokeAsync(HttpContext context, ILogger<RequestLoggingContextMiddleware> logger)
    {
        var userId = context.User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        var username = context.User.FindFirst(ClaimTypes.Name)?.Value;
        var roles = string.Join(",", context.User.FindAll(ClaimTypes.Role).Select(c => c.Value));

        var state = new Dictionary<string, object>
        {
            ["UserId"] = userId ?? "anonymous",
            ["Username"] = username ?? "anonymous",
            ["Roles"] = roles,
            ["ClientIp"] = context.Connection.RemoteIpAddress?.ToString() ?? "unknown",
            ["RequestPath"] = context.Request.Path.Value ?? "/"
        };

        using (logger.BeginScope(state))
        {
            await _next(context);
        }
    }
}
