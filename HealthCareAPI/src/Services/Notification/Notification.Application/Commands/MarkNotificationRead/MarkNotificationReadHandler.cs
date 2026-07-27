using HealthCare.Notification.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Notification.Application.Commands.SendNotification;

public sealed class MarkNotificationReadHandler : IRequestHandler<MarkNotificationReadCommand, Result>
{
    private readonly INotificationRepository _notificationRepository;
    private readonly IUnitOfWork _unitOfWork;

    public MarkNotificationReadHandler(
        INotificationRepository notificationRepository,
        IUnitOfWork unitOfWork)
    {
        _notificationRepository = notificationRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result> Handle(MarkNotificationReadCommand request, CancellationToken ct)
    {
        var inAppNotification = await _notificationRepository
            .GetInAppNotificationByIdAsync(request.InAppNotificationId, ct);

        if (inAppNotification is null)
            return Result.Failure("In-app notification not found.");

        if (inAppNotification.IsRead)
            return Result.Success();

        inAppNotification.IsRead = true;
        inAppNotification.ReadAt = DateTime.UtcNow;
        inAppNotification.UpdatedDate = DateTime.UtcNow;

        await _notificationRepository.UpdateInAppNotificationAsync(inAppNotification, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Result.Success();
    }
}
