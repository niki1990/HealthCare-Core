import { Injectable, inject, signal, computed } from '@angular/core';
import { ApiService } from '@services/api.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { DoctorDto, DoctorListDto, CreateDoctorRequest } from '@models/doctor.model';

interface DoctorState {
  doctors: DoctorListDto[];
  selectedDoctor: DoctorDto | null;
  isLoading: boolean;
  error: string | null;
}

@Injectable({ providedIn: 'root' })
export class DoctorStore {
  private readonly api = inject(ApiService);
  private readonly logger = inject(LoggerService);
  private readonly notification = inject(NotificationService);

  private readonly state = signal<DoctorState>({
    doctors: [],
    selectedDoctor: null,
    isLoading: false,
    error: null,
  });

  readonly doctors = computed(() => this.state().doctors);
  readonly selectedDoctor = computed(() => this.state().selectedDoctor);
  readonly isLoading = computed(() => this.state().isLoading);
  readonly error = computed(() => this.state().error);
  readonly activeDoctors = computed(() => this.state().doctors.filter((d) => d.isActive));
  readonly acceptingPatientsDoctors = computed(() =>
    this.state().doctors.filter((d) => d.isAcceptingPatients),
  );

  loadDoctors(): void {
    this.patchState({ isLoading: true });

    this.api.get<DoctorListDto[]>(API_ENDPOINTS.DOCTORS.BASE).subscribe({
      next: (doctors) => {
        this.patchState({ doctors, isLoading: false, error: null });
      },
      error: (err) => {
        this.logger.error('DoctorStore', 'Failed to load doctors', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  loadDoctorById(id: string): void {
    this.patchState({ isLoading: true });

    this.api.get<DoctorDto>(API_ENDPOINTS.DOCTORS.BY_ID(id)).subscribe({
      next: (doctor) => {
        this.patchState({ selectedDoctor: doctor, isLoading: false, error: null });
      },
      error: (err) => {
        this.logger.error('DoctorStore', 'Failed to load doctor', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  createDoctor(request: CreateDoctorRequest): void {
    this.patchState({ isLoading: true });

    this.api.post<DoctorDto>(API_ENDPOINTS.DOCTORS.BASE, request).subscribe({
      next: (doctor) => {
        this.state.update((current) => ({
          ...current,
          doctors: [
            {
              doctorId: doctor.doctorId,
              doctorNumber: doctor.doctorNumber,
              firstName: doctor.firstName,
              lastName: doctor.lastName,
              title: doctor.title,
              departmentName: doctor.departmentName,
              primarySpecialtyName: doctor.primarySpecialtyName,
              email: doctor.email,
              primaryPhone: doctor.primaryPhone,
              consultationFee: doctor.consultationFee,
              isActive: doctor.isActive,
              isAcceptingPatients: doctor.isAcceptingPatients,
            },
            ...current.doctors,
          ],
          isLoading: false,
          error: null,
        }));
        this.notification.success('Doctor created successfully.');
      },
      error: (err) => {
        this.logger.error('DoctorStore', 'Failed to create doctor', err);
        this.patchState({ isLoading: false, error: err.message });
        this.notification.error(err.message || 'Failed to create doctor.');
      },
    });
  }

  clearSelectedDoctor(): void {
    this.patchState({ selectedDoctor: null });
  }

  private patchState(partial: Partial<DoctorState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
