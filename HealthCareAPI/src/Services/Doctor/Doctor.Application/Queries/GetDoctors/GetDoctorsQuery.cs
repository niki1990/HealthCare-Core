using HealthCare.Doctor.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Doctor.Application.Queries.GetDoctors;

public record GetDoctorsQuery : IRequest<Result<IReadOnlyList<DoctorListDto>>>;
