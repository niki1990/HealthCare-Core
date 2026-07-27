using System.Collections.Concurrent;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that supports idempotent requests using the X-Idempotency-Key header.
/// If a POST/PUT/PATCH request includes this header, the response is cached and
/// subsequent requests with the same key return the cached response (preventing duplicates).
/// 
/// Important for payment processing, appointment booking, and any non-retryable operation.
/// In production, replace the in-memory cache with Redis for distributed scenarios.
/// </summary>
public sealed class IdempotencyMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<IdempotencyMiddleware> _logger;
    private static readonly ConcurrentDictionary<string, CachedResponse> _cache = new();
    private const string IdempotencyHeader = "X-Idempotency-Key";

    public IdempotencyMiddleware(RequestDelegate next, ILogger<IdempotencyMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        // Only apply to mutating requests
        if (!IsMutatingRequest(context.Request.Method))
        {
            await _next(context);
            return;
        }

        // Check for idempotency key header
        if (!context.Request.Headers.TryGetValue(IdempotencyHeader, out var idempotencyKey) ||
            string.IsNullOrWhiteSpace(idempotencyKey))
        {
            await _next(context);
            return;
        }

        var key = $"{context.Request.Method}:{context.Request.Path}:{idempotencyKey}";

        // Check if we've already processed this request
        if (_cache.TryGetValue(key, out var cached))
        {
            _logger.LogInformation(
                "Idempotent request detected. Returning cached response for key: {Key}", key);

            context.Response.StatusCode = cached.StatusCode;
            context.Response.ContentType = cached.ContentType;
            context.Response.Headers["X-Idempotent-Replayed"] = "true";
            await context.Response.WriteAsync(cached.Body);
            return;
        }

        // Capture the response
        var originalBodyStream = context.Response.Body;
        using var responseBody = new MemoryStream();
        context.Response.Body = responseBody;

        await _next(context);

        // Cache the response
        responseBody.Seek(0, SeekOrigin.Begin);
        var body = await new StreamReader(responseBody).ReadToEndAsync();

        var cachedResponse = new CachedResponse(
            context.Response.StatusCode,
            context.Response.ContentType ?? "application/json",
            body,
            DateTime.UtcNow.AddHours(24));

        _cache.TryAdd(key, cachedResponse);

        // Write the response back to the original stream
        responseBody.Seek(0, SeekOrigin.Begin);
        await responseBody.CopyToAsync(originalBodyStream);
        context.Response.Body = originalBodyStream;

        // Cleanup expired entries periodically
        if (_cache.Count > 1000)
        {
            CleanupExpired();
        }
    }

    private static bool IsMutatingRequest(string method)
        => method is "POST" or "PUT" or "PATCH";

    private static void CleanupExpired()
    {
        var expired = _cache.Where(kvp => kvp.Value.ExpiresAt < DateTime.UtcNow).ToList();
        foreach (var item in expired)
        {
            _cache.TryRemove(item.Key, out _);
        }
    }

    private record CachedResponse(int StatusCode, string ContentType, string Body, DateTime ExpiresAt);
}
