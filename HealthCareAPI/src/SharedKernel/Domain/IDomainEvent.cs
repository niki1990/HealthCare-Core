using MediatR;

namespace HealthCare.SharedKernel.Domain;

/// <summary>
/// Marker interface for domain events, extending MediatR's notification interface.
/// </summary>
public interface IDomainEvent : INotification
{
    /// <summary>
    /// Gets the date and time when the domain event occurred (UTC).
    /// </summary>
    DateTime OccurredOn => DateTime.UtcNow;
}
