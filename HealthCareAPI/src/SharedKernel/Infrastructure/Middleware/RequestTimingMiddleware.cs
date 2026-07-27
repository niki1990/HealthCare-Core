using System.Diagnostics;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that measures request processing time and adds it as a response header.
/// Logs slow requests (>500ms) as warnings for performance monitoring.
/// </summary>
public sealed class RequestTimingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<RequestTimingMiddleware> _logger;
    private const int SlowRequestThresholdMs = 500;

    public RequestTimingMiddleware(RequestDelegate next, ILogger<RequestTimingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var stopwatch = Stopwatch.StartNew();

        context.Response.OnStarting(() =>
        {
            stopwatch.Stop();
            context.Response.Headers["X-Response-Time"] = $"{stopwatch.ElapsedMilliseconds}ms";
            return Task.CompletedTask;
        });

        await _next(context);

        stopwatch.Stop();

        if (stopwatch.ElapsedMilliseconds > SlowRequestThresholdMs)
        {
            _logger.LogWarning(
                "[SLOW REQUEST] {Method} {Path} took {ElapsedMs}ms (threshold: {Threshold}ms)",
                context.Request.Method,
                context.Request.Path,
                stopwatch.ElapsedMilliseconds,
                SlowRequestThresholdMs);
        }
    }
}
