using HealthCare.Notification.Application.Commands.SendNotification;
using HealthCare.Notification.Application.Queries.GetNotifications;
using HealthCare.Notification.Application.Queries.GetUserNotifications;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HealthCare.Notification.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly IMediator _mediator;

    public NotificationsController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpGet("user/{userId:guid}")]
    public async Task<IActionResult> GetUserNotifications(Guid userId, CancellationToken ct)
    {
        var query = new GetUserNotificationsQuery(userId);
        var result = await _mediator.Send(query, ct);
        return result.IsSuccess
            ? Ok(result.Value)
            : BadRequest(new { errors = result.Errors });
    }

    [HttpGet("{userId:guid}/all")]
    public async Task<IActionResult> GetNotifications(Guid userId, CancellationToken ct)
    {
        var query = new GetNotificationsQuery(userId);
        var result = await _mediator.Send(query, ct);
        return result.IsSuccess
            ? Ok(result.Value)
            : BadRequest(new { errors = result.Errors });
    }

    [HttpPost]
    public async Task<IActionResult> Send([FromBody] SendNotificationCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return result.IsSuccess
            ? CreatedAtAction(nameof(GetNotifications), new { userId = command.RecipientUserId }, result.Value)
            : BadRequest(new { errors = result.Errors });
    }

    [HttpPut("{inAppNotificationId:guid}/mark-read")]
    public async Task<IActionResult> MarkAsRead(Guid inAppNotificationId, CancellationToken ct)
    {
        var command = new MarkNotificationReadCommand(inAppNotificationId);
        var result = await _mediator.Send(command, ct);
        return result.IsSuccess
            ? NoContent()
            : BadRequest(new { errors = result.Errors });
    }
}
