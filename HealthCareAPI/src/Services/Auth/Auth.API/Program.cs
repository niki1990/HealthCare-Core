using HealthCare.Auth.Infrastructure;
using HealthCare.SharedKernel.Audit;
using HealthCare.SharedKernel.Infrastructure.Extensions;
using Scalar.AspNetCore;
using Serilog;

var builder = WebApplication.CreateBuilder(args);

// Configure Serilog
builder.Host.UseSerilog((context, loggerConfig) =>
{
    loggerConfig.ReadFrom.Configuration(context.Configuration);
});

// Add services
builder.Services.AddControllers();
builder.Services.AddOpenApi();
builder.Services.AddSharedAuthentication(builder.Configuration);

// Auth-specific services
builder.Services.AddAuthInfrastructure(builder.Configuration);
builder.Services.AddMediatR(cfg =>
    cfg.RegisterServicesFromAssembly(typeof(HealthCare.Auth.Application.Commands.Login.LoginCommand).Assembly));

// Audit Logging
builder.Services.AddAuditLogging(builder.Configuration, new AuditServiceConfig(
    ServiceId: Guid.Parse(builder.Configuration["Audit:ServiceId"] ?? "00000000-0000-0000-0000-000000000001"),
    CreateActionId: Guid.Parse(builder.Configuration["Audit:CreateActionId"] ?? "00000000-0000-0000-0000-000000000001"),
    UpdateActionId: Guid.Parse(builder.Configuration["Audit:UpdateActionId"] ?? "00000000-0000-0000-0000-000000000002"),
    DeleteActionId: Guid.Parse(builder.Configuration["Audit:DeleteActionId"] ?? "00000000-0000-0000-0000-000000000003")));

// Health checks
builder.Services.AddSharedHealthChecks()
    .AddSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection")!,
        name: "sqlserver",
        tags: ["ready", "db"]);

var app = builder.Build();

// ============================================================
// Middleware Pipeline (order matters!)
// ============================================================
// 1. Maintenance mode check (short-circuit if in maintenance)
app.UseMaintenanceMode();

// 2. Correlation ID (generate/propagate trace ID for distributed tracing)
app.UseCorrelationId();

// 3. Global exception handler (catch all unhandled exceptions → Problem Details)
app.UseGlobalExceptionHandler();

// 4. Request timing (measure and expose response time)
app.UseRequestTiming();

// 5. Request size limit (reject oversized payloads early)
app.UseRequestSizeLimit(maxBytes: 5 * 1024 * 1024); // 5MB for Auth

// 6. API version headers (add service name + version to response)
app.UseApiVersionHeader("HealthCare.Auth");

// 7. Audit: API access logging
app.UseApiAccessLogging(Guid.Parse(builder.Configuration["Audit:ServiceId"] ?? "00000000-0000-0000-0000-000000000001"));

// 8. Scalar API docs (dev only)
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference(options =>
    {
        options.WithTitle("HealthCare Auth API");
        options.WithTheme(ScalarTheme.BluePlanet);
        options.WithDefaultHttpClient(ScalarTarget.CSharp, ScalarClient.HttpClient);
    });
}

// 9. Serilog request logging
app.UseSerilogRequestLogging();

// 10. Authentication & Authorization
app.UseAuthentication();
app.UseAuthorization();

// 11. User context enrichment for logs (AFTER auth so claims are available)
app.UseRequestLoggingContext();

// 12. Idempotency support for POST/PUT/PATCH
app.UseIdempotency();

// Endpoints
app.MapControllers();
app.MapSharedHealthChecks();

app.Run();

// Make Program class accessible for integration tests (WebApplicationFactory<Program>)
public partial class Program { }
