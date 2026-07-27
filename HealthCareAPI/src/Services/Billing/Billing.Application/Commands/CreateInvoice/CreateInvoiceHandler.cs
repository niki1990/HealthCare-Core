using HealthCare.Billing.Application.DTOs;
using HealthCare.Billing.Domain.Entities;
using HealthCare.Billing.Domain.Interfaces;
using HealthCare.SharedKernel.Application;
using HealthCare.SharedKernel.Domain;
using MediatR;

namespace HealthCare.Billing.Application.Commands.CreateInvoice;

public sealed class CreateInvoiceHandler : IRequestHandler<CreateInvoiceCommand, Result<InvoiceDto>>
{
    private readonly IInvoiceRepository _invoiceRepository;
    private readonly IUnitOfWork _unitOfWork;

    public CreateInvoiceHandler(IInvoiceRepository invoiceRepository, IUnitOfWork unitOfWork)
    {
        _invoiceRepository = invoiceRepository;
        _unitOfWork = unitOfWork;
    }

    public async Task<Result<InvoiceDto>> Handle(CreateInvoiceCommand request, CancellationToken ct)
    {
        if (await _invoiceRepository.ExistsByInvoiceNumberAsync(request.InvoiceNumber, ct))
            return Result.Failure<InvoiceDto>("An invoice with this number already exists.");

        var invoice = new Invoice
        {
            InvoiceId = Guid.NewGuid(),
            InvoiceNumber = request.InvoiceNumber,
            PatientId = request.PatientId,
            DoctorId = request.DoctorId,
            AppointmentId = request.AppointmentId,
            InsuranceClaimId = request.InsuranceClaimId,
            InvoiceDate = request.InvoiceDate,
            DueDate = request.DueDate,
            SubTotal = request.SubTotal,
            DiscountAmount = request.DiscountAmount,
            TaxAmount = request.TaxAmount,
            TotalAmount = request.TotalAmount,
            InsuranceCoveredAmount = request.InsuranceCoveredAmount,
            PatientDueAmount = request.PatientDueAmount,
            PaidAmount = 0,
            Status = "Draft",
            CurrencyCode = request.CurrencyCode,
            Notes = request.Notes,
            CreatedDate = DateTime.UtcNow,
            CreatedBy = "system"
        };

        foreach (var item in request.LineItems)
        {
            invoice.LineItems.Add(new InvoiceLineItem
            {
                InvoiceLineItemId = Guid.NewGuid(),
                InvoiceId = invoice.InvoiceId,
                ServiceCodeId = item.ServiceCodeId,
                Description = item.Description,
                Quantity = item.Quantity,
                UnitPrice = item.UnitPrice,
                DiscountPercent = item.DiscountPercent,
                DiscountAmount = item.DiscountAmount,
                TaxRateId = item.TaxRateId,
                TaxAmount = item.TaxAmount,
                LineTotal = item.LineTotal,
                Notes = item.Notes,
                CreatedDate = DateTime.UtcNow,
                CreatedBy = "system"
            });
        }

        await _invoiceRepository.AddAsync(invoice, ct);
        await _unitOfWork.SaveChangesAsync(ct);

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

        return Result.Success(new InvoiceDto(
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
            lineItemDtos));
    }
}
