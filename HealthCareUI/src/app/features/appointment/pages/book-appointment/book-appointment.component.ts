import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { MatSelectModule } from '@angular/material/select';
import { MatDatepickerModule } from '@angular/material/datepicker';
import { MatNativeDateModule } from '@angular/material/core';
import { MatIconModule } from '@angular/material/icon';
import { MatStepperModule } from '@angular/material/stepper';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { AppointmentStore } from '@stores/appointment.store';
import { DoctorStore } from '@stores/doctor.store';
import { PatientStore } from '@stores/patient.store';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-book-appointment',
  standalone: true,
  imports: [
    CommonModule, ReactiveFormsModule, MatCardModule, MatFormFieldModule,
    MatInputModule, MatButtonModule, MatSelectModule, MatDatepickerModule,
    MatNativeDateModule, MatIconModule, MatStepperModule, MatCheckboxModule,
    MatProgressSpinnerModule, PageHeaderComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="book-appointment-page">
      <hc-page-header
        title="Book Appointment"
        subtitle="Schedule a new appointment"
        [breadcrumbs]="breadcrumbs" />

      <mat-card class="form-card">
        <mat-stepper linear #stepper>
          <!-- Step 1: Patient & Doctor -->
          <mat-step [stepControl]="selectionForm" label="Select Patient & Doctor">
            <form [formGroup]="selectionForm">
              <div class="step-content">
                <h4 class="step-subtitle">Choose the patient and doctor for this appointment</h4>
                <div class="form-row two-col">
                  <mat-form-field>
                    <mat-label>Patient</mat-label>
                    <mat-select formControlName="patientId">
                      @for (patient of patientStore.patients(); track patient.patientId) {
                        <mat-option [value]="patient.patientId">
                          {{ patient.firstName }} {{ patient.lastName }} ({{ patient.patientNumber }})
                        </mat-option>
                      }
                    </mat-select>
                    <mat-icon matPrefix>person</mat-icon>
                    @if (selectionForm.get('patientId')?.hasError('required') && selectionForm.get('patientId')?.touched) {
                      <mat-error>Patient is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Doctor</mat-label>
                    <mat-select formControlName="doctorId">
                      @for (doctor of doctorStore.activeDoctors(); track doctor.doctorId) {
                        <mat-option [value]="doctor.doctorId">
                          {{ doctor.firstName }} {{ doctor.lastName }} - {{ doctor.primarySpecialtyName }}
                        </mat-option>
                      }
                    </mat-select>
                    <mat-icon matPrefix>medical_services</mat-icon>
                    @if (selectionForm.get('doctorId')?.hasError('required') && selectionForm.get('doctorId')?.touched) {
                      <mat-error>Doctor is required</mat-error>
                    }
                  </mat-form-field>
                </div>
              </div>
              <div class="step-actions">
                <button mat-stroked-button type="button" (click)="onCancel()">Cancel</button>
                <button mat-flat-button color="primary" matStepperNext [disabled]="selectionForm.invalid">
                  Next <mat-icon>arrow_forward</mat-icon>
                </button>
              </div>
            </form>
          </mat-step>

          <!-- Step 2: Date & Time -->
          <mat-step [stepControl]="scheduleForm" label="Schedule">
            <form [formGroup]="scheduleForm">
              <div class="step-content">
                <h4 class="step-subtitle">Select appointment date, time and duration</h4>
                <div class="form-row three-col">
                  <mat-form-field>
                    <mat-label>Date</mat-label>
                    <input matInput [matDatepicker]="datePicker" formControlName="appointmentDate"
                           [min]="minDate" placeholder="Select date">
                    <mat-datepicker-toggle matSuffix [for]="datePicker" />
                    <mat-datepicker #datePicker />
                    @if (scheduleForm.get('appointmentDate')?.hasError('required') && scheduleForm.get('appointmentDate')?.touched) {
                      <mat-error>Date is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Start Time</mat-label>
                    <input matInput type="time" formControlName="startTime">
                    <mat-icon matPrefix>schedule</mat-icon>
                    @if (scheduleForm.get('startTime')?.hasError('required') && scheduleForm.get('startTime')?.touched) {
                      <mat-error>Start time is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Duration (minutes)</mat-label>
                    <mat-select formControlName="durationMinutes">
                      <mat-option [value]="15">15 min</mat-option>
                      <mat-option [value]="30">30 min</mat-option>
                      <mat-option [value]="45">45 min</mat-option>
                      <mat-option [value]="60">60 min</mat-option>
                      <mat-option [value]="90">90 min</mat-option>
                    </mat-select>
                  </mat-form-field>
                </div>
                <div class="form-row two-col">
                  <mat-form-field>
                    <mat-label>Appointment Type</mat-label>
                    <mat-select formControlName="appointmentTypeId">
                      <mat-option value="consultation">General Consultation</mat-option>
                      <mat-option value="followup">Follow-up</mat-option>
                      <mat-option value="procedure">Procedure</mat-option>
                      <mat-option value="emergency">Emergency</mat-option>
                      <mat-option value="checkup">Regular Check-up</mat-option>
                    </mat-select>
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Room Number</mat-label>
                    <input matInput formControlName="roomNumber" placeholder="e.g., 101">
                  </mat-form-field>
                </div>
                <mat-checkbox formControlName="isTelemedicine" color="primary">
                  This is a telemedicine appointment
                </mat-checkbox>
                @if (scheduleForm.get('isTelemedicine')?.value) {
                  <mat-form-field class="full-width" style="margin-top: 16px">
                    <mat-label>Telemedicine URL</mat-label>
                    <input matInput formControlName="telemedicineUrl" placeholder="https://meet.example.com/...">
                    <mat-icon matPrefix>videocam</mat-icon>
                  </mat-form-field>
                }
              </div>
              <div class="step-actions">
                <button mat-stroked-button matStepperPrevious>
                  <mat-icon>arrow_back</mat-icon> Back
                </button>
                <button mat-flat-button color="primary" matStepperNext [disabled]="scheduleForm.invalid">
                  Next <mat-icon>arrow_forward</mat-icon>
                </button>
              </div>
            </form>
          </mat-step>

          <!-- Step 3: Details & Confirm -->
          <mat-step label="Confirm">
            <form [formGroup]="detailsForm">
              <div class="step-content">
                <h4 class="step-subtitle">Additional details and notes</h4>
                <mat-form-field class="full-width">
                  <mat-label>Chief Complaint</mat-label>
                  <textarea matInput formControlName="chiefComplaint" rows="3"
                            placeholder="Describe the reason for this appointment..."></textarea>
                </mat-form-field>
                <mat-form-field class="full-width">
                  <mat-label>Patient Notes</mat-label>
                  <textarea matInput formControlName="patientNotes" rows="2"
                            placeholder="Any notes from the patient..."></textarea>
                </mat-form-field>
                <mat-form-field class="full-width">
                  <mat-label>Internal Notes</mat-label>
                  <textarea matInput formControlName="internalNotes" rows="2"
                            placeholder="Staff-only notes..."></textarea>
                </mat-form-field>
              </div>
              <div class="step-actions">
                <button mat-stroked-button matStepperPrevious>
                  <mat-icon>arrow_back</mat-icon> Back
                </button>
                <button mat-flat-button color="primary" (click)="onSubmit()"
                        [disabled]="appointmentStore.isLoading()">
                  @if (appointmentStore.isLoading()) {
                    <mat-spinner diameter="18" />
                  }
                  <mat-icon>event_available</mat-icon> Book Appointment
                </button>
              </div>
            </form>
          </mat-step>
        </mat-stepper>
      </mat-card>
    </div>
  `,
  styles: [`
    .form-card { border-radius: 12px; padding: 24px; }
    .step-content { padding: 24px 0; }
    .step-subtitle { font-size: 14px; color: var(--text-secondary); margin: 0 0 20px; font-weight: 400; }
    .form-row {
      display: grid; gap: 16px; margin-bottom: 8px;
      &.two-col { grid-template-columns: 1fr 1fr; }
      &.three-col { grid-template-columns: 1fr 1fr 1fr; }
      @media (max-width: 768px) { &.two-col, &.three-col { grid-template-columns: 1fr; } }
    }
    .full-width { width: 100%; }
    .step-actions {
      display: flex; justify-content: space-between; align-items: center;
      padding-top: 16px; border-top: 1px solid var(--border-color); margin-top: 16px;
    }
  `],
})
export class BookAppointmentComponent implements OnInit {
  readonly appointmentStore = inject(AppointmentStore);
  readonly patientStore = inject(PatientStore);
  readonly doctorStore = inject(DoctorStore);
  private readonly fb = inject(FormBuilder);
  private readonly router = inject(Router);

  selectionForm!: FormGroup;
  scheduleForm!: FormGroup;
  detailsForm!: FormGroup;
  readonly minDate = new Date();

  readonly breadcrumbs: BreadcrumbItem[] = [
    { label: 'Appointments', route: '/appointments', icon: 'event' },
    { label: 'Book' },
  ];

  ngOnInit(): void {
    this.patientStore.loadPatients();
    this.doctorStore.loadDoctors();

    this.selectionForm = this.fb.group({
      patientId: ['', Validators.required],
      doctorId: ['', Validators.required],
    });

    this.scheduleForm = this.fb.group({
      appointmentDate: ['', Validators.required],
      startTime: ['', Validators.required],
      durationMinutes: [30, Validators.required],
      appointmentTypeId: ['consultation', Validators.required],
      roomNumber: [''],
      isTelemedicine: [false],
      telemedicineUrl: [''],
    });

    this.detailsForm = this.fb.group({
      chiefComplaint: [''],
      patientNotes: [''],
      internalNotes: [''],
    });
  }

  onSubmit(): void {
    const selection = this.selectionForm.value;
    const schedule = this.scheduleForm.value;
    const details = this.detailsForm.value;

    const aptDate = schedule.appointmentDate instanceof Date
      ? schedule.appointmentDate.toISOString().split('T')[0]
      : schedule.appointmentDate;

    const startTimeParts = schedule.startTime.split(':');
    const startMinutes = parseInt(startTimeParts[0]) * 60 + parseInt(startTimeParts[1]);
    const endMinutes = startMinutes + schedule.durationMinutes;
    const endTime = `${String(Math.floor(endMinutes / 60)).padStart(2, '0')}:${String(endMinutes % 60).padStart(2, '0')}`;

    this.appointmentStore.bookAppointment({
      patientId: selection.patientId,
      doctorId: selection.doctorId,
      appointmentTypeId: schedule.appointmentTypeId,
      appointmentStatusId: 'scheduled',
      appointmentDate: aptDate,
      startTime: schedule.startTime,
      endTime,
      durationMinutes: schedule.durationMinutes,
      chiefComplaint: details.chiefComplaint || undefined,
      roomNumber: schedule.roomNumber || undefined,
      isTelemedicine: schedule.isTelemedicine,
      telemedicineUrl: schedule.isTelemedicine ? schedule.telemedicineUrl : undefined,
      isRecurring: false,
      patientNotes: details.patientNotes || undefined,
      internalNotes: details.internalNotes || undefined,
    });

    this.router.navigate(['/appointments']);
  }

  onCancel(): void {
    this.router.navigate(['/appointments']);
  }
}
