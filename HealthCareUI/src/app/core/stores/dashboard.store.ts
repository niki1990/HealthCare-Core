import { Injectable, inject, signal, computed } from '@angular/core';
import { forkJoin } from 'rxjs';
import { ApiService } from '@services/api.service';
import { LoggerService } from '@services/logger.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { AppointmentListDto } from '@models/appointment.model';
import { DashboardCard } from '@models/common.model';

interface DashboardState {
  totalPatients: number;
  totalDoctors: number;
  totalAppointmentsToday: number;
  totalRevenue: number;
  recentAppointments: AppointmentListDto[];
  isLoading: boolean;
  error: string | null;
}

@Injectable({ providedIn: 'root' })
export class DashboardStore {
  private readonly api = inject(ApiService);
  private readonly logger = inject(LoggerService);

  private readonly state = signal<DashboardState>({
    totalPatients: 0,
    totalDoctors: 0,
    totalAppointmentsToday: 0,
    totalRevenue: 0,
    recentAppointments: [],
    isLoading: false,
    error: null,
  });

  readonly isLoading = computed(() => this.state().isLoading);
  readonly recentAppointments = computed(() => this.state().recentAppointments);

  readonly dashboardCards = computed<DashboardCard[]>(() => {
    const s = this.state();
    return [
      {
        title: 'Total Patients',
        value: s.totalPatients,
        icon: 'people',
        color: '#1976d2',
        route: '/patients',
      },
      {
        title: 'Total Doctors',
        value: s.totalDoctors,
        icon: 'medical_services',
        color: '#4caf50',
        route: '/doctors',
      },
      {
        title: "Today's Appointments",
        value: s.totalAppointmentsToday,
        icon: 'event',
        color: '#ff9800',
        route: '/appointments',
      },
      {
        title: 'Revenue (Month)',
        value: `$${s.totalRevenue.toLocaleString()}`,
        icon: 'payments',
        color: '#9c27b0',
        route: '/billing',
      },
    ];
  });

  loadDashboard(): void {
    this.patchState({ isLoading: true });

    forkJoin({
      appointments: this.api.get<AppointmentListDto[]>(API_ENDPOINTS.APPOINTMENTS.BASE),
    }).subscribe({
      next: ({ appointments }) => {
        const today = new Date().toISOString().split('T')[0];
        const todayAppointments = appointments.filter((a) => a.appointmentDate === today);

        this.patchState({
          totalAppointmentsToday: todayAppointments.length,
          recentAppointments: appointments.slice(0, 10),
          isLoading: false,
          error: null,
        });
      },
      error: (err) => {
        this.logger.error('DashboardStore', 'Failed to load dashboard data', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  private patchState(partial: Partial<DashboardState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
