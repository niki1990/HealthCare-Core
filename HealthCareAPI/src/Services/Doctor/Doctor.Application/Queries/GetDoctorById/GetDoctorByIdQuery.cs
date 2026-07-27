using HealthCare.Doctor.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Doctor.Application.Queries.GetDoctorById;

public record GetDoctorByIdQuery(Guid DoctorId) : IRequest<Result<DoctorDto>>;
