using System.Reflection;
using Microsoft.AspNetCore.Http;

namespace HealthCare.SharedKernel.Infrastructure.Middleware;

/// <summary>
/// Middleware that adds API version and service info headers to every response.
/// Useful for debugging which service version is deployed and responding.
/// </summary>
public sealed class ApiVersionHeaderMiddleware
{
    private readonly RequestDelegate _next;
    private readonly string _serviceName;
    private readonly string _version;

    public ApiVersionHeaderMiddleware(RequestDelegate next, string serviceName)
    {
        _next = next;
        _serviceName = serviceName;
        _version = Assembly.GetEntryAssembly()?
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?
            .InformationalVersion ?? "1.0.0";
    }

    public async Task InvokeAsync(HttpContext context)
    {
        context.Response.OnStarting(() =>
        {
            context.Response.Headers["X-Service-Name"] = _serviceName;
            context.Response.Headers["X-Api-Version"] = _version;
            return Task.CompletedTask;
        });

        await _next(context);
    }
}
