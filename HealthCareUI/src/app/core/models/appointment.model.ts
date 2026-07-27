export interface AppointmentDto {
  appointmentId: string;
  appointmentNumber: string;
  patientId: string;
  doctorId: string;
  availabilitySlotId?: string;
  appointmentTypeId: string;
  appointmentTypeName?: string;
  appointmentStatusId: string;
  appointmentStatusName?: string;
  appointmentDate: string;
  startTime: string;
  endTime: string;
  durationMinutes: number;
  chiefComplaint?: string;
  specialtyId?: string;
  roomNumber?: string;
  isTelemedicine: boolean;
  telemedicineUrl?: string;
  isRecurring: boolean;
  recurrencePatternId?: string;
  parentAppointmentId?: string;
  recurrenceEndDate?: string;
  bookedBy: string;
  bookedAt: string;
  confirmedAt?: string;
  reminderSentAt?: string;
  patientNotes?: string;
  internalNotes?: string;
  createdDate: string;
}

export interface AppointmentListDto {
  appointmentId: string;
  appointmentNumber: string;
  patientId: string;
  doctorId: string;
  appointmentTypeName?: string;
  appointmentStatusName?: string;
  appointmentDate: string;
  startTime: string;
  endTime: string;
  durationMinutes: number;
  isTelemedicine: boolean;
  roomNumber?: string;
}

export interface BookAppointmentRequest {
  patientId: string;
  doctorId: string;
  availabilitySlotId?: string;
  appointmentTypeId: string;
  appointmentStatusId: string;
  appointmentDate: string;
  startTime: string;
  endTime: string;
  durationMinutes: number;
  chiefComplaint?: string;
  specialtyId?: string;
  roomNumber?: string;
  isTelemedicine: boolean;
  telemedicineUrl?: string;
  isRecurring: boolean;
  recurrencePatternId?: string;
  parentAppointmentId?: string;
  recurrenceEndDate?: string;
  patientNotes?: string;
  internalNotes?: string;
}
