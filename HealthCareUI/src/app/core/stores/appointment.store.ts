import { Injectable, inject, signal, computed } from '@angular/core';
import { ApiService } from '@services/api.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { AppointmentDto, AppointmentListDto, BookAppointmentRequest } from '@models/appointment.model';

interface AppointmentState {
  appointments: AppointmentListDto[];
  selectedAppointment: AppointmentDto | null;
  todayAppointments: AppointmentListDto[];
  isLoading: boolean;
  error: string | null;
}

@Injectable({ providedIn: 'root' })
export class AppointmentStore {
  private readonly api = inject(ApiService);
  private readonly logger = inject(LoggerService);
  private readonly notification = inject(NotificationService);

  private readonly state = signal<AppointmentState>({
    appointments: [],
    selectedAppointment: null,
    todayAppointments: [],
    isLoading: false,
    error: null,
  });

  readonly appointments = computed(() => this.state().appointments);
  readonly selectedAppointment = computed(() => this.state().selectedAppointment);
  readonly todayAppointments = computed(() => this.state().todayAppointments);
  readonly isLoading = computed(() => this.state().isLoading);
  readonly error = computed(() => this.state().error);
  readonly appointmentCount = computed(() => this.state().appointments.length);

  loadAppointments(): void {
    this.patchState({ isLoading: true });

    this.api.get<AppointmentListDto[]>(API_ENDPOINTS.APPOINTMENTS.BASE).subscribe({
      next: (appointments) => {
        const today = new Date().toISOString().split('T')[0];
        const todayAppointments = appointments.filter((a) => a.appointmentDate === today);

        this.patchState({
          appointments,
          todayAppointments,
          isLoading: false,
          error: null,
        });
      },
      error: (err) => {
        this.logger.error('AppointmentStore', 'Failed to load appointments', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  loadAppointmentById(id: string): void {
    this.patchState({ isLoading: true });

    this.api.get<AppointmentDto>(API_ENDPOINTS.APPOINTMENTS.BY_ID(id)).subscribe({
      next: (appointment) => {
        this.patchState({ selectedAppointment: appointment, isLoading: false, error: null });
      },
      error: (err) => {
        this.logger.error('AppointmentStore', 'Failed to load appointment', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  bookAppointment(request: BookAppointmentRequest): void {
    this.patchState({ isLoading: true });

    this.api.post<AppointmentDto>(API_ENDPOINTS.APPOINTMENTS.BASE, request).subscribe({
      next: (appointment) => {
        this.state.update((current) => ({
          ...current,
          appointments: [
            {
              appointmentId: appointment.appointmentId,
              appointmentNumber: appointment.appointmentNumber,
              patientId: appointment.patientId,
              doctorId: appointment.doctorId,
              appointmentTypeName: appointment.appointmentTypeName,
              appointmentStatusName: appointment.appointmentStatusName,
              appointmentDate: appointment.appointmentDate,
              startTime: appointment.startTime,
              endTime: appointment.endTime,
              durationMinutes: appointment.durationMinutes,
              isTelemedicine: appointment.isTelemedicine,
              roomNumber: appointment.roomNumber,
            },
            ...current.appointments,
          ],
          isLoading: false,
          error: null,
        }));
        this.notification.success('Appointment booked successfully.');
      },
      error: (err) => {
        this.logger.error('AppointmentStore', 'Failed to book appointment', err);
        this.patchState({ isLoading: false, error: err.message });
        this.notification.error(err.message || 'Failed to book appointment.');
      },
    });
  }

  clearSelectedAppointment(): void {
    this.patchState({ selectedAppointment: null });
  }

  private patchState(partial: Partial<AppointmentState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
