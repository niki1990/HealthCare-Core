export interface InvoiceDto {
  invoiceId: string;
  invoiceNumber: string;
  patientId: string;
  doctorId: string;
  appointmentId: string;
  insuranceClaimId?: string;
  invoiceDate: string;
  dueDate: string;
  subTotal: number;
  discountAmount: number;
  taxAmount: number;
  totalAmount: number;
  insuranceCoveredAmount: number;
  patientDueAmount: number;
  paidAmount: number;
  outstandingAmount?: number;
  status: string;
  currencyCode: string;
  notes?: string;
  voidedAt?: string;
  voidedBy?: string;
  voidReason?: string;
  createdDate: string;
  lineItems: InvoiceLineItemDto[];
}

export interface InvoiceListDto {
  invoiceId: string;
  invoiceNumber: string;
  patientId: string;
  doctorId: string;
  invoiceDate: string;
  dueDate: string;
  totalAmount: number;
  paidAmount: number;
  outstandingAmount?: number;
  status: string;
  currencyCode: string;
}

export interface InvoiceLineItemDto {
  invoiceLineItemId: string;
  serviceCodeId: string;
  description: string;
  quantity: number;
  unitPrice: number;
  discountPercent: number;
  discountAmount: number;
  taxRateId?: string;
  taxAmount: number;
  lineTotal: number;
  notes?: string;
}

export interface CreateInvoiceRequest {
  invoiceNumber: string;
  patientId: string;
  doctorId: string;
  appointmentId: string;
  insuranceClaimId?: string;
  invoiceDate: string;
  dueDate: string;
  subTotal: number;
  discountAmount: number;
  taxAmount: number;
  totalAmount: number;
  insuranceCoveredAmount: number;
  patientDueAmount: number;
  currencyCode: string;
  notes?: string;
  lineItems: CreateInvoiceLineItemRequest[];
}

export interface CreateInvoiceLineItemRequest {
  serviceCodeId: string;
  description: string;
  quantity: number;
  unitPrice: number;
  discountPercent: number;
  discountAmount: number;
  taxRateId?: string;
  taxAmount: number;
  lineTotal: number;
  notes?: string;
}
