namespace HealthCare.SharedKernel.Application;

/// <summary>
/// Provides an abstraction for accessing the current date and time,
/// enabling testability and consistent time handling across the application.
/// </summary>
public interface IDateTimeProvider
{
    /// <summary>
    /// Gets the current UTC date and time.
    /// </summary>
    DateTime UtcNow { get; }

    /// <summary>
    /// Gets the current local date and time.
    /// </summary>
    DateTime Now { get; }
}
