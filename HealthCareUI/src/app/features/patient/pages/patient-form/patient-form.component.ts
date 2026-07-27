import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, ActivatedRoute } from '@angular/router';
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
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { PatientStore } from '@stores/patient.store';
import { AuthStore } from '@stores/auth.store';
import { CustomValidators } from '@utils/validators.util';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-patient-form',
  standalone: true,
  imports: [
    CommonModule, ReactiveFormsModule, MatCardModule, MatFormFieldModule,
    MatInputModule, MatButtonModule, MatSelectModule, MatDatepickerModule,
    MatNativeDateModule, MatIconModule, MatStepperModule, MatProgressSpinnerModule,
    PageHeaderComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="patient-form-page">
      <hc-page-header
        [title]="isEditMode ? 'Edit Patient' : 'Register New Patient'"
        [subtitle]="isEditMode ? 'Update patient information' : 'Fill in the patient details below'"
        [breadcrumbs]="breadcrumbs" />

      <mat-card class="form-card">
        <mat-stepper linear #stepper>
          <!-- Step 1: Personal Info -->
          <mat-step [stepControl]="personalForm" label="Personal Information">
            <form [formGroup]="personalForm">
              <div class="step-content">
                <div class="form-row three-col">
                  <mat-form-field>
                    <mat-label>First Name</mat-label>
                    <input matInput formControlName="firstName" placeholder="Enter first name">
                    <mat-icon matPrefix>person</mat-icon>
                    @if (personalForm.get('firstName')?.hasError('required') && personalForm.get('firstName')?.touched) {
                      <mat-error>First name is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Middle Name</mat-label>
                    <input matInput formControlName="middleName" placeholder="Optional">
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Last Name</mat-label>
                    <input matInput formControlName="lastName" placeholder="Enter last name">
                    @if (personalForm.get('lastName')?.hasError('required') && personalForm.get('lastName')?.touched) {
                      <mat-error>Last name is required</mat-error>
                    }
                  </mat-form-field>
                </div>
                <div class="form-row three-col">
                  <mat-form-field>
                    <mat-label>Date of Birth</mat-label>
                    <input matInput [matDatepicker]="dobPicker" formControlName="dateOfBirth" placeholder="MM/DD/YYYY">
                    <mat-datepicker-toggle matSuffix [for]="dobPicker" />
                    <mat-datepicker #dobPicker />
                    @if (personalForm.get('dateOfBirth')?.hasError('required') && personalForm.get('dateOfBirth')?.touched) {
                      <mat-error>Date of birth is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Gender</mat-label>
                    <mat-select formControlName="genderId">
                      <mat-option value="male">Male</mat-option>
                      <mat-option value="female">Female</mat-option>
                      <mat-option value="other">Other</mat-option>
                    </mat-select>
                    @if (personalForm.get('genderId')?.hasError('required') && personalForm.get('genderId')?.touched) {
                      <mat-error>Gender is required</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Blood Type</mat-label>
                    <mat-select formControlName="bloodTypeId">
                      <mat-option value="">Not specified</mat-option>
                      <mat-option value="a-pos">A+</mat-option>
                      <mat-option value="a-neg">A-</mat-option>
                      <mat-option value="b-pos">B+</mat-option>
                      <mat-option value="b-neg">B-</mat-option>
                      <mat-option value="ab-pos">AB+</mat-option>
                      <mat-option value="ab-neg">AB-</mat-option>
                      <mat-option value="o-pos">O+</mat-option>
                      <mat-option value="o-neg">O-</mat-option>
                    </mat-select>
                  </mat-form-field>
                </div>
                <div class="form-row two-col">
                  <mat-form-field>
                    <mat-label>National ID</mat-label>
                    <input matInput formControlName="nationalId" placeholder="Government issued ID">
                    <mat-icon matPrefix>badge</mat-icon>
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Nationality</mat-label>
                    <input matInput formControlName="nationality" placeholder="Country of nationality">
                    <mat-icon matPrefix>flag</mat-icon>
                  </mat-form-field>
                </div>
              </div>
              <div class="step-actions">
                <span></span>
                <button mat-flat-button color="primary" matStepperNext
                        [disabled]="personalForm.invalid">
                  Next <mat-icon>arrow_forward</mat-icon>
                </button>
              </div>
            </form>
          </mat-step>

          <!-- Step 2: Contact Info -->
          <mat-step [stepControl]="contactForm" label="Contact Details">
            <form [formGroup]="contactForm">
              <div class="step-content">
                <div class="form-row two-col">
                  <mat-form-field>
                    <mat-label>Primary Phone</mat-label>
                    <input matInput formControlName="primaryPhone" placeholder="+1 (555) 000-0000">
                    <mat-icon matPrefix>phone</mat-icon>
                    @if (contactForm.get('primaryPhone')?.hasError('required') && contactForm.get('primaryPhone')?.touched) {
                      <mat-error>Phone number is required</mat-error>
                    }
                    @if (contactForm.get('primaryPhone')?.hasError('invalidPhone') && contactForm.get('primaryPhone')?.touched) {
                      <mat-error>Please enter a valid phone number</mat-error>
                    }
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Secondary Phone</mat-label>
                    <input matInput formControlName="secondaryPhone" placeholder="Optional">
                    <mat-icon matPrefix>phone_android</mat-icon>
                  </mat-form-field>
                </div>
                <mat-form-field class="full-width">
                  <mat-label>Email Address</mat-label>
                  <input matInput type="email" formControlName="email" placeholder="patient@example.com">
                  <mat-icon matPrefix>email</mat-icon>
                  @if (contactForm.get('email')?.hasError('email') && contactForm.get('email')?.touched) {
                    <mat-error>Enter a valid email address</mat-error>
                  }
                </mat-form-field>
              </div>
              <div class="step-actions">
                <button mat-stroked-button matStepperPrevious>
                  <mat-icon>arrow_back</mat-icon> Back
                </button>
                <button mat-flat-button color="primary" matStepperNext
                        [disabled]="contactForm.invalid">
                  Next <mat-icon>arrow_forward</mat-icon>
                </button>
              </div>
            </form>
          </mat-step>

          <!-- Step 3: Address -->
          <mat-step [stepControl]="addressForm" label="Address">
            <form [formGroup]="addressForm">
              <div class="step-content">
                <mat-form-field class="full-width">
                  <mat-label>Address Line 1</mat-label>
                  <input matInput formControlName="addressLine1" placeholder="Street address">
                  <mat-icon matPrefix>home</mat-icon>
                </mat-form-field>
                <mat-form-field class="full-width">
                  <mat-label>Address Line 2</mat-label>
                  <input matInput formControlName="addressLine2" placeholder="Apartment, suite, etc.">
                </mat-form-field>
                <div class="form-row three-col">
                  <mat-form-field>
                    <mat-label>City</mat-label>
                    <input matInput formControlName="city">
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>State / Province</mat-label>
                    <input matInput formControlName="state">
                  </mat-form-field>
                  <mat-form-field>
                    <mat-label>Postal Code</mat-label>
                    <input matInput formControlName="postalCode">
                  </mat-form-field>
                </div>
                <mat-form-field>
                  <mat-label>Country</mat-label>
                  <input matInput formControlName="country" placeholder="Country">
                  <mat-icon matPrefix>public</mat-icon>
                </mat-form-field>
              </div>
              <div class="step-actions">
                <button mat-stroked-button matStepperPrevious>
                  <mat-icon>arrow_back</mat-icon> Back
                </button>
                <button mat-flat-button color="primary" (click)="onSubmit()"
                        [disabled]="patientStore.isLoading()">
                  @if (patientStore.isLoading()) {
                    <mat-spinner diameter="18" />
                  }
                  {{ isEditMode ? 'Update Patient' : 'Register Patient' }}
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
export class PatientFormComponent implements OnInit {
  readonly patientStore = inject(PatientStore);
  private readonly authStore = inject(AuthStore);
  private readonly fb = inject(FormBuilder);
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);

  personalForm!: FormGroup;
  contactForm!: FormGroup;
  addressForm!: FormGroup;
  isEditMode = false;
  breadcrumbs: BreadcrumbItem[] = [];

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    this.isEditMode = !!id;
    this.breadcrumbs = [
      { label: 'Patients', route: '/patients', icon: 'people' },
      { label: this.isEditMode ? 'Edit' : 'Register' },
    ];

    this.personalForm = this.fb.group({
      firstName: ['', [Validators.required, Validators.maxLength(100)]],
      middleName: [''],
      lastName: ['', [Validators.required, Validators.maxLength(100)]],
      dateOfBirth: ['', [Validators.required]],
      genderId: ['', [Validators.required]],
      bloodTypeId: [''],
      nationalId: [''],
      nationality: [''],
    });

    this.contactForm = this.fb.group({
      primaryPhone: ['', [Validators.required, CustomValidators.phone]],
      secondaryPhone: ['', [CustomValidators.phone]],
      email: ['', [CustomValidators.email]],
    });

    this.addressForm = this.fb.group({
      addressLine1: [''],
      addressLine2: [''],
      city: [''],
      state: [''],
      postalCode: [''],
      country: [''],
    });

    if (this.isEditMode && id) {
      this.patientStore.loadPatientById(id);
    }
  }

  onSubmit(): void {
    if (this.personalForm.invalid || this.contactForm.invalid) {
      this.personalForm.markAllAsTouched();
      this.contactForm.markAllAsTouched();
      return;
    }

    const userId = this.authStore.user()?.userId || '';
    const dob = this.personalForm.get('dateOfBirth')?.value;
    const dateOfBirth = dob instanceof Date ? dob.toISOString().split('T')[0] : dob;

    const request = {
      userId,
      ...this.personalForm.value,
      ...this.contactForm.value,
      ...this.addressForm.value,
      dateOfBirth,
    };

    this.patientStore.createPatient(request);
    this.router.navigate(['/patients']);
  }
}
