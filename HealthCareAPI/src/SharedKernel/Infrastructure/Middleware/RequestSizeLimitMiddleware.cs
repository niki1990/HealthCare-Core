using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that enforces a maximum request body size limit.
/// Rejects requests exceeding the limit with 413 Payload Too Large.
/// This protects the service from oversized payloads that could cause memory issues.
/// </summary>
public sealed class RequestSizeLimitMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<RequestSizeLimitMiddleware> _logger;
    private readonly long _maxRequestSizeBytes;

    public RequestSizeLimitMiddleware(
        RequestDelegate next,
        ILogger<RequestSizeLimitMiddleware> logger,
        long maxRequestSizeBytes = 10 * 1024 * 1024) // Default: 10MB
    {
        _next = next;
        _logger = logger;
        _maxRequestSizeBytes = maxRequestSizeBytes;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        if (context.Request.ContentLength.HasValue &&
            context.Request.ContentLength.Value > _maxRequestSizeBytes)
        {
            _logger.LogWarning(
                "Request rejected: body size {Size} bytes exceeds limit of {Limit} bytes. Path: {Path}",
                context.Request.ContentLength.Value,
                _maxRequestSizeBytes,
                context.Request.Path);

            context.Response.StatusCode = StatusCodes.Status413PayloadTooLarge;
            await context.Response.WriteAsJsonAsync(new
            {
                status = 413,
                title = "Payload Too Large",
                detail = $"Request body cannot exceed {_maxRequestSizeBytes / (1024 * 1024)}MB."
            });
            return;
        }

        await _next(context);
    }
}
