import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { MatTabsModule } from '@angular/material/tabs';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { LoadingSpinnerComponent } from '@shared/components/loading-spinner/loading-spinner.component';
import { StatusBadgeComponent } from '@shared/components/status-badge/status-badge.component';
import { PatientStore } from '@stores/patient.store';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-patient-detail',
  standalone: true,
  imports: [
    CommonModule, RouterLink, MatCardModule, MatIconModule,
    MatButtonModule, MatTabsModule, PageHeaderComponent,
    LoadingSpinnerComponent, StatusBadgeComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="patient-detail-page">
      <hc-page-header
        title="Patient Details"
        [breadcrumbs]="breadcrumbs" />

      @if (patientStore.isLoading()) {
        <hc-loading-spinner [overlay]="false" message="Loading patient..." />
      } @else if (patientStore.selectedPatient(); as patient) {
        <mat-card class="patient-card">
          <div class="patient-header">
            <div class="patient-avatar">
              {{ patient.firstName.charAt(0) }}{{ patient.lastName.charAt(0) }}
            </div>
            <div class="patient-info">
              <h2>{{ patient.firstName }} {{ patient.middleName || '' }} {{ patient.lastName }}</h2>
              <p>{{ patient.patientNumber }} | {{ patient.genderName }} | {{ patient.dateOfBirth }}</p>
              <hc-status-badge [status]="patient.isActive ? 'Active' : 'Inactive'" />
            </div>
            <div class="patient-actions">
              <button mat-stroked-button [routerLink]="['/patients', patient.patientId, 'edit']">
                <mat-icon>edit</mat-icon> Edit
              </button>
            </div>
          </div>
        </mat-card>

        <mat-tab-group>
          <mat-tab label="Personal Info">
            <div class="tab-content">
              <div class="info-grid">
                <div class="info-item"><label>Email</label><span>{{ patient.email || '—' }}</span></div>
                <div class="info-item"><label>Phone</label><span>{{ patient.primaryPhone }}</span></div>
                <div class="info-item"><label>Nationality</label><span>{{ patient.nationality || '—' }}</span></div>
                <div class="info-item"><label>Blood Type</label><span>{{ patient.bloodTypeName || '—' }}</span></div>
                <div class="info-item"><label>Address</label><span>{{ patient.addressLine1 || '—' }}, {{ patient.city || '' }} {{ patient.state || '' }}</span></div>
              </div>
            </div>
          </mat-tab>
          <mat-tab label="Emergency Contacts">
            <div class="tab-content">
              @for (contact of patient.emergencyContacts; track contact.emergencyContactId) {
                <div class="contact-card">
                  <strong>{{ contact.firstName }} {{ contact.lastName }}</strong>
                  <span>{{ contact.relationship }} | {{ contact.primaryPhone }}</span>
                </div>
              } @empty {
                <p class="empty-text">No emergency contacts on file.</p>
              }
            </div>
          </mat-tab>
          <mat-tab label="Allergies">
            <div class="tab-content">
              @for (allergy of patient.allergies; track allergy.patientAllergyId) {
                <div class="allergy-card">
                  <strong>{{ allergy.allergenName }}</strong>
                  <span>{{ allergy.allergyTypeName }} | Severity: {{ allergy.severityName }}</span>
                </div>
              } @empty {
                <p class="empty-text">No known allergies.</p>
              }
            </div>
          </mat-tab>
          <mat-tab label="Medications">
            <div class="tab-content">
              @for (med of patient.medications; track med.patientMedicationId) {
                <div class="med-card">
                  <strong>{{ med.medicationName }}</strong>
                  <span>{{ med.dosage }} | {{ med.frequency }}</span>
                </div>
              } @empty {
                <p class="empty-text">No current medications.</p>
              }
            </div>
          </mat-tab>
        </mat-tab-group>
      }
    </div>
  `,
  styles: [`
    .patient-card { border-radius: 12px; margin-bottom: 24px; }
    .patient-header { display: flex; align-items: center; gap: 16px; padding: 24px; flex-wrap: wrap; }
    .patient-avatar {
      width: 64px; height: 64px; border-radius: 50%; background: var(--color-primary);
      color: white; display: flex; align-items: center; justify-content: center;
      font-size: 22px; font-weight: 600; flex-shrink: 0;
    }
    .patient-info { flex: 1; h2 { margin: 0; } p { margin: 4px 0 8px; color: var(--text-secondary); font-size: 13px; } }
    .patient-actions { display: flex; gap: 8px; }
    .tab-content { padding: 24px; }
    .info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 16px; }
    .info-item { display: flex; flex-direction: column; gap: 4px;
      label { font-size: 12px; color: var(--text-secondary); font-weight: 500; }
      span { font-size: 14px; color: var(--text-primary); }
    }
    .contact-card, .allergy-card, .med-card {
      display: flex; flex-direction: column; gap: 4px; padding: 12px;
      border: 1px solid var(--border-color); border-radius: 8px; margin-bottom: 8px;
      span { font-size: 13px; color: var(--text-secondary); }
    }
    .empty-text { color: var(--text-secondary); text-align: center; padding: 24px; }
  `],
})
export class PatientDetailComponent implements OnInit {
  readonly patientStore = inject(PatientStore);
  private readonly route = inject(ActivatedRoute);

  readonly breadcrumbs: BreadcrumbItem[] = [
    { label: 'Patients', route: '/patients', icon: 'people' },
    { label: 'Details' },
  ];

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.patientStore.loadPatientById(id);
    }
  }
}
