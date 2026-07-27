import { Injectable, inject, signal, computed } from '@angular/core';
import { ApiService } from '@services/api.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { PatientDto, PatientDetailDto, CreatePatientRequest } from '@models/patient.model';
import { PagedResult, PaginationParams } from '@models/common.model';

interface PatientState {
  patients: PatientDto[];
  selectedPatient: PatientDetailDto | null;
  totalCount: number;
  pageNumber: number;
  pageSize: number;
  totalPages: number;
  isLoading: boolean;
  error: string | null;
  searchTerm: string;
}

@Injectable({ providedIn: 'root' })
export class PatientStore {
  private readonly api = inject(ApiService);
  private readonly logger = inject(LoggerService);
  private readonly notification = inject(NotificationService);

  private readonly state = signal<PatientState>({
    patients: [],
    selectedPatient: null,
    totalCount: 0,
    pageNumber: 1,
    pageSize: 20,
    totalPages: 0,
    isLoading: false,
    error: null,
    searchTerm: '',
  });

  readonly patients = computed(() => this.state().patients);
  readonly selectedPatient = computed(() => this.state().selectedPatient);
  readonly totalCount = computed(() => this.state().totalCount);
  readonly pageNumber = computed(() => this.state().pageNumber);
  readonly pageSize = computed(() => this.state().pageSize);
  readonly totalPages = computed(() => this.state().totalPages);
  readonly isLoading = computed(() => this.state().isLoading);
  readonly error = computed(() => this.state().error);

  loadPatients(params?: Partial<PaginationParams>): void {
    const currentState = this.state();
    const pagination: PaginationParams = {
      pageNumber: params?.pageNumber ?? currentState.pageNumber,
      pageSize: params?.pageSize ?? currentState.pageSize,
      searchTerm: params?.searchTerm ?? currentState.searchTerm,
      sortColumn: params?.sortColumn,
      sortDirection: params?.sortDirection,
    };

    this.patchState({ isLoading: true });

    this.api.getWithPagination<PagedResult<PatientDto>>(API_ENDPOINTS.PATIENTS.BASE, pagination).subscribe({
      next: (result) => {
        this.patchState({
          patients: result.items,
          totalCount: result.totalCount,
          pageNumber: result.pageNumber,
          pageSize: result.pageSize,
          totalPages: result.totalPages,
          isLoading: false,
          error: null,
        });
      },
      error: (err) => {
        this.logger.error('PatientStore', 'Failed to load patients', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  loadPatientById(patientId: string): void {
    this.patchState({ isLoading: true });

    this.api.get<PatientDetailDto>(API_ENDPOINTS.PATIENTS.BY_ID(patientId)).subscribe({
      next: (patient) => {
        this.patchState({ selectedPatient: patient, isLoading: false, error: null });
      },
      error: (err) => {
        this.logger.error('PatientStore', 'Failed to load patient', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  createPatient(request: CreatePatientRequest): void {
    this.patchState({ isLoading: true });

    this.api.post<PatientDto>(API_ENDPOINTS.PATIENTS.BASE, request).subscribe({
      next: (patient) => {
        this.state.update((current) => ({
          ...current,
          patients: [patient, ...current.patients],
          totalCount: current.totalCount + 1,
          isLoading: false,
          error: null,
        }));
        this.notification.success('Patient created successfully.');
      },
      error: (err) => {
        this.logger.error('PatientStore', 'Failed to create patient', err);
        this.patchState({ isLoading: false, error: err.message });
        this.notification.error(err.message || 'Failed to create patient.');
      },
    });
  }

  setSearchTerm(searchTerm: string): void {
    this.patchState({ searchTerm, pageNumber: 1 });
    this.loadPatients();
  }

  clearSelectedPatient(): void {
    this.patchState({ selectedPatient: null });
  }

  private patchState(partial: Partial<PatientState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
