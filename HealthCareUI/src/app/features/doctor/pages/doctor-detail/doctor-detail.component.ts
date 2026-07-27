import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule, CurrencyPipe } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { MatTabsModule } from '@angular/material/tabs';
import { MatChipsModule } from '@angular/material/chips';
import { MatDividerModule } from '@angular/material/divider';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { LoadingSpinnerComponent } from '@shared/components/loading-spinner/loading-spinner.component';
import { StatusBadgeComponent } from '@shared/components/status-badge/status-badge.component';
import { DoctorStore } from '@stores/doctor.store';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-doctor-detail',
  standalone: true,
  imports: [
    CommonModule, RouterLink, CurrencyPipe, MatCardModule, MatIconModule,
    MatButtonModule, MatTabsModule, MatChipsModule, MatDividerModule,
    PageHeaderComponent, LoadingSpinnerComponent, StatusBadgeComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <hc-page-header title="Doctor Profile" [breadcrumbs]="breadcrumbs" />

    @if (doctorStore.isLoading()) {
      <hc-loading-spinner [overlay]="false" message="Loading doctor profile..." />
    } @else if (doctorStore.selectedDoctor(); as doc) {
      <!-- Profile Header -->
      <mat-card class="profile-card">
        <div class="profile-header">
          <div class="profile-avatar">
            @if (doc.profilePhotoUrl) {
              <img [src]="doc.profilePhotoUrl" alt="Doctor photo">
            } @else {
              <span>{{ doc.firstName.charAt(0) }}{{ doc.lastName.charAt(0) }}</span>
            }
          </div>
          <div class="profile-info">
            <h2>{{ doc.title || 'Dr.' }} {{ doc.firstName }} {{ doc.lastName }} {{ doc.suffix || '' }}</h2>
            <p class="profile-specialty">{{ doc.primarySpecialtyName }} &middot; {{ doc.departmentName }}</p>
            <div class="profile-badges">
              <hc-status-badge [status]="doc.isActive ? 'Active' : 'Inactive'" />
              @if (doc.isAcceptingPatients) {
                <mat-chip class="accepting-chip">Accepting Patients</mat-chip>
              }
            </div>
          </div>
          <div class="profile-actions">
            <button mat-stroked-button [routerLink]="['/doctors', doc.doctorId, 'edit']">
              <mat-icon>edit</mat-icon> Edit Profile
            </button>
          </div>
        </div>
      </mat-card>

      <!-- Detail Tabs -->
      <mat-tab-group class="detail-tabs">
        <mat-tab label="Overview">
          <div class="tab-content">
            <div class="info-section">
              <h4>Professional Information</h4>
              <div class="info-grid">
                <div class="info-item"><label>Doctor #</label><span>{{ doc.doctorNumber }}</span></div>
                <div class="info-item"><label>License</label><span>{{ doc.licenseNumber }}</span></div>
                <div class="info-item"><label>License State</label><span>{{ doc.licenseState || '—' }}</span></div>
                <div class="info-item"><label>License Expiry</label><span>{{ doc.licenseExpiryDate }}</span></div>
                <div class="info-item"><label>NPI Number</label><span>{{ doc.npiNumber || '—' }}</span></div>
                <div class="info-item"><label>DEA Number</label><span>{{ doc.deaNumber || '—' }}</span></div>
                <div class="info-item"><label>Experience</label><span>{{ doc.yearsOfExperience ? doc.yearsOfExperience + ' years' : '—' }}</span></div>
                <div class="info-item"><label>Join Date</label><span>{{ doc.joinDate }}</span></div>
              </div>
            </div>
            <mat-divider />
            <div class="info-section">
              <h4>Fees</h4>
              <div class="info-grid">
                <div class="info-item"><label>Consultation Fee</label><span class="fee">{{ doc.consultationFee | currency }}</span></div>
                <div class="info-item"><label>Follow-up Fee</label><span class="fee">{{ doc.followUpFee | currency }}</span></div>
              </div>
            </div>
            <mat-divider />
            <div class="info-section">
              <h4>Contact</h4>
              <div class="info-grid">
                <div class="info-item"><label>Email</label><span>{{ doc.email }}</span></div>
                <div class="info-item"><label>Phone</label><span>{{ doc.primaryPhone }}</span></div>
                <div class="info-item"><label>Secondary Phone</label><span>{{ doc.secondaryPhone || '—' }}</span></div>
              </div>
            </div>
            @if (doc.biography) {
              <mat-divider />
              <div class="info-section">
                <h4>Biography</h4>
                <p class="biography">{{ doc.biography }}</p>
              </div>
            }
          </div>
        </mat-tab>
        <mat-tab label="Schedule">
          <div class="tab-content">
            <div class="empty-tab">
              <mat-icon>event_note</mat-icon>
              <p>Schedule management - available in next phase</p>
            </div>
          </div>
        </mat-tab>
        <mat-tab label="Appointments">
          <div class="tab-content">
            <div class="empty-tab">
              <mat-icon>calendar_month</mat-icon>
              <p>Appointment history will appear here</p>
            </div>
          </div>
        </mat-tab>
      </mat-tab-group>
    }
  `,
  styles: [`
    .profile-card { border-radius: 12px; margin-bottom: 24px; }
    .profile-header { display: flex; align-items: center; gap: 20px; padding: 24px; flex-wrap: wrap; }
    .profile-avatar {
      width: 80px; height: 80px; border-radius: 50%; background: var(--color-primary);
      color: white; display: flex; align-items: center; justify-content: center;
      font-size: 28px; font-weight: 600; flex-shrink: 0; overflow: hidden;
      img { width: 100%; height: 100%; object-fit: cover; }
    }
    .profile-info { flex: 1; h2 { margin: 0; font-size: 22px; } }
    .profile-specialty { margin: 4px 0 8px; color: var(--text-secondary); font-size: 14px; }
    .profile-badges { display: flex; gap: 8px; align-items: center; }
    .accepting-chip { font-size: 11px; }
    .profile-actions { display: flex; gap: 8px; }
    .detail-tabs { margin-top: 0; }
    .tab-content { padding: 24px; }
    .info-section { padding: 16px 0; h4 { margin: 0 0 12px; font-size: 15px; font-weight: 600; } }
    .info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; }
    .info-item {
      display: flex; flex-direction: column; gap: 2px;
      label { font-size: 12px; color: var(--text-secondary); font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; }
      span { font-size: 14px; color: var(--text-primary); }
      .fee { font-weight: 600; color: var(--color-primary); font-size: 16px; }
    }
    .biography { font-size: 14px; line-height: 1.6; color: var(--text-secondary); }
    .empty-tab { display: flex; flex-direction: column; align-items: center; padding: 48px; color: var(--text-secondary);
      mat-icon { font-size: 48px; width: 48px; height: 48px; opacity: 0.4; margin-bottom: 12px; }
      p { margin: 0; }
    }
  `],
})
export class DoctorDetailComponent implements OnInit {
  readonly doctorStore = inject(DoctorStore);
  private readonly route = inject(ActivatedRoute);

  readonly breadcrumbs: BreadcrumbItem[] = [
    { label: 'Doctors', route: '/doctors', icon: 'medical_services' },
    { label: 'Profile' },
  ];

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) this.doctorStore.loadDoctorById(id);
  }
}
