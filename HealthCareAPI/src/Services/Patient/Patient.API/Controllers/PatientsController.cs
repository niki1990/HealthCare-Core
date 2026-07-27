using HealthCare.Patient.Application.Commands.CreatePatient;
using HealthCare.Patient.Application.Queries.GetPatientById;
using HealthCare.Patient.Application.Queries.GetPatients;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace HealthCare.Patient.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class PatientsController : ControllerBase
{
    private readonly IMediator _mediator;

    public PatientsController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> GetAll(
        [FromQuery] int pageNumber = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] string? searchTerm = null,
        CancellationToken ct = default)
    {
        var result = await _mediator.Send(new GetPatientsQuery(pageNumber, pageSize, searchTerm), ct);
        return result.IsSuccess ? Ok(result.Value) : BadRequest(new { errors = result.Errors });
    }

    [HttpGet("{patientId:guid}")]
    public async Task<IActionResult> GetById(Guid patientId, CancellationToken ct)
    {
        var result = await _mediator.Send(new GetPatientByIdQuery(patientId), ct);
        return result.IsSuccess ? Ok(result.Value) : NotFound(new { errors = result.Errors });
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreatePatientCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return result.IsSuccess
            ? CreatedAtAction(nameof(GetById), new { patientId = result.Value.PatientId }, result.Value)
            : BadRequest(new { errors = result.Errors });
    }
}
