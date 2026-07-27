import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { MatCardModule } from '@angular/material/card';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { LoadingSpinnerComponent } from '@shared/components/loading-spinner/loading-spinner.component';
import { AppointmentStore } from '@stores/appointment.store';

@Component({
  selector: 'hc-appointment-detail',
  standalone: true,
  imports: [CommonModule, MatCardModule, PageHeaderComponent, LoadingSpinnerComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <hc-page-header title="Appointment Details" />
    @if (store.isLoading()) {
      <hc-loading-spinner [overlay]="false" />
    } @else if (store.selectedAppointment(); as apt) {
      <mat-card>
        <h2>{{ apt.appointmentNumber }}</h2>
        <p>Date: {{ apt.appointmentDate }} | {{ apt.startTime }} - {{ apt.endTime }}</p>
        <p>Type: {{ apt.appointmentTypeName }} | Status: {{ apt.appointmentStatusName }}</p>
        <p>Complaint: {{ apt.chiefComplaint || 'None' }}</p>
      </mat-card>
    }
  `,
  styles: [`mat-card { padding: 24px; border-radius: 12px; }`],
})
export class AppointmentDetailComponent implements OnInit {
  readonly store = inject(AppointmentStore);
  private readonly route = inject(ActivatedRoute);

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) this.store.loadAppointmentById(id);
  }
}
