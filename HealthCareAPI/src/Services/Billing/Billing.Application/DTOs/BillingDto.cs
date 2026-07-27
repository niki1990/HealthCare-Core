namespace HealthCare.Billing.Application.DTOs;

public record InvoiceDto(
    Guid InvoiceId,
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
    decimal PaidAmount,
    decimal? OutstandingAmount,
    string Status,
    string CurrencyCode,
    string? Notes,
    DateTime? VoidedAt,
    string? VoidedBy,
    string? VoidReason,
    DateTime CreatedDate,
    IReadOnlyList<InvoiceLineItemDto> LineItems);

public record InvoiceListDto(
    Guid InvoiceId,
    string InvoiceNumber,
    Guid PatientId,
    Guid DoctorId,
    DateOnly InvoiceDate,
    DateOnly DueDate,
    decimal TotalAmount,
    decimal PaidAmount,
    decimal? OutstandingAmount,
    string Status,
    string CurrencyCode);

public record InvoiceLineItemDto(
    Guid InvoiceLineItemId,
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
