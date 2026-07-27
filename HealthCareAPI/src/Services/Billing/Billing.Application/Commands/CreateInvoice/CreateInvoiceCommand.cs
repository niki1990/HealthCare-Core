using HealthCare.Billing.Application.DTOs;
using HealthCare.SharedKernel.Application;
using MediatR;

namespace HealthCare.Billing.Application.Commands.CreateInvoice;

public record CreateInvoiceCommand(
    string InvoiceNumber,
    Guid PatientId,
    Guid DoctorId,
    Guid AppointmentId,
    Guid? InsuranceClaimId,
    DateOnly InvoiceDate,
    DateOnly DueDate,
    decimal SubTotal,
    decimal DiscountAmount,
    decimal TaxAmount,
    decimal TotalAmount,
    decimal InsuranceCoveredAmount,
    decimal PatientDueAmount,
    string CurrencyCode,
    string? Notes,
    List<CreateInvoiceLineItemCommand> LineItems) : IRequest<Result<InvoiceDto>>;

public record CreateInvoiceLineItemCommand(
    Guid ServiceCodeId,
    string Description,
    decimal Quantity,
    decimal UnitPrice,
    decimal DiscountPercent,
    decimal DiscountAmount,
    Guid? TaxRateId,
    decimal TaxAmount,
    decimal LineTotal,
    string? Notes);
