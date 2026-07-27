using HealthCare.Auth.Infrastructure.Persistence;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HealthCare.Auth.IntegrationTests;

/// <summary>
/// Custom WebApplicationFactory - demonstrates:
/// 1. Replacing SQL Server with InMemory database for tests
/// 2. Overriding DI registrations for testing
/// 3. Seeding test data
/// This is the standard pattern for ASP.NET Core integration tests.
/// </summary>
public class CustomWebApplicationFactory : WebApplicationFactory<Program>
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureServices(services =>
        {
            // Remove the real DbContext registration
            var descriptor = services.SingleOrDefault(
                d => d.ServiceType == typeof(DbContextOptions<AuthDbContext>));

            if (descriptor != null)
                services.Remove(descriptor);

            // Add InMemory database for testing
            services.AddDbContext<AuthDbContext>(options =>
            {
                options.UseInMemoryDatabase("AuthDb_IntegrationTests");
            });

            // Ensure database is created and seeded
            var sp = services.BuildServiceProvider();
            using var scope = sp.CreateScope();
            var db = scope.ServiceProvider.GetRequiredService<AuthDbContext>();
            db.Database.EnsureCreated();

            SeedTestData(db);
        });

        builder.UseEnvironment("Development");
    }

    private static void SeedTestData(AuthDbContext context)
    {
        if (context.Roles.Any()) return;

        context.Roles.Add(new Domain.Entities.Role
        {
            RoleId = Guid.NewGuid(),
            RoleName = "Patient",
            Description = "Default patient role",
            IsActive = true,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "seed",
            UpdatedDate = DateTime.UtcNow,
            UpdatedBy = "seed"
        });

        context.Roles.Add(new Domain.Entities.Role
        {
            RoleId = Guid.NewGuid(),
            RoleName = "Doctor",
            Description = "Doctor role",
            IsActive = true,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "seed",
            UpdatedDate = DateTime.UtcNow,
            UpdatedBy = "seed"
        });

        context.SaveChanges();
    }
}
