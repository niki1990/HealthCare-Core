using HealthCare.Billing.Application.DTOs;
using HealthCare.Billing.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Billing.Application.Queries.GetInvoices;

public sealed class GetInvoicesHandler : IRequestHandler<GetInvoicesQuery, Result<IReadOnlyList<InvoiceListDto>>>
{
    private readonly IInvoiceRepository _invoiceRepository;

    public GetInvoicesHandler(IInvoiceRepository invoiceRepository)
    {
        _invoiceRepository = invoiceRepository;
    }

    public async Task<Result<IReadOnlyList<InvoiceListDto>>> Handle(GetInvoicesQuery request, CancellationToken ct)
    {
        var invoices = await _invoiceRepository.GetAllAsync(ct);

        var dtos = invoices.Select(i => new InvoiceListDto(
            i.InvoiceId,
            i.InvoiceNumber,
            i.PatientId,
            i.DoctorId,
            i.InvoiceDate,
            i.DueDate,
            i.TotalAmount,
            i.PaidAmount,
            i.OutstandingAmount,
            i.Status,
            i.CurrencyCode)).ToList();

        return Result.Success<IReadOnlyList<InvoiceListDto>>(dtos);
    }
}
