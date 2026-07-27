using HealthCare.Billing.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Billing.Application.Queries.GetInvoices;

public record GetInvoicesQuery : IRequest<Result<IReadOnlyList<InvoiceListDto>>>;
