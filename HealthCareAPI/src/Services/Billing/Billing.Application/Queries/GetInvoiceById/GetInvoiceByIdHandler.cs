using HealthCare.Billing.Application.DTOs;
using HealthCare.Billing.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Billing.Application.Queries.GetInvoiceById;

public sealed class GetInvoiceByIdHandler : IRequestHandler<GetInvoiceByIdQuery, Result<InvoiceDto>>
{
    private readonly IInvoiceRepository _invoiceRepository;

    public GetInvoiceByIdHandler(IInvoiceRepository invoiceRepository)
    {
        _invoiceRepository = invoiceRepository;
    }

    public async Task<Result<InvoiceDto>> Handle(GetInvoiceByIdQuery request, CancellationToken ct)
    {
        var invoice = await _invoiceRepository.GetByIdAsync(request.InvoiceId, ct);

        if (invoice is null)
            return Result.Failure<InvoiceDto>("Invoice not found.");

        var lineItemDtos = invoice.LineItems.Select(li => new InvoiceLineItemDto(
            li.InvoiceLineItemId,
            li.ServiceCodeId,
            li.Description,
            li.Quantity,
            li.UnitPrice,
            li.DiscountPercent,
            li.DiscountAmount,
            li.TaxRateId,
            li.TaxAmount,
            li.LineTotal,
            li.Notes)).ToList();

        var dto = new InvoiceDto(
            invoice.InvoiceId,
            invoice.InvoiceNumber,
            invoice.PatientId,
            invoice.DoctorId,
            invoice.AppointmentId,
            invoice.InsuranceClaimId,
            invoice.InvoiceDate,
            invoice.DueDate,
            invoice.SubTotal,
            invoice.DiscountAmount,
            invoice.TaxAmount,
            invoice.TotalAmount,
            invoice.InsuranceCoveredAmount,
            invoice.PatientDueAmount,
            invoice.PaidAmount,
            invoice.OutstandingAmount,
            invoice.Status,
            invoice.CurrencyCode,
            invoice.Notes,
            invoice.VoidedAt,
            invoice.VoidedBy,
            invoice.VoidReason,
            invoice.CreatedDate,
            lineItemDtos);

        return Result.Success(dto);
    }
}
