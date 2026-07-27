import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { DataTableComponent } from '@shared/components/data-table/data-table.component';
import { AppointmentStore } from '@stores/appointment.store';
import { TableColumn, TableAction } from '@models/common.model';
import { AppointmentListDto } from '@models/appointment.model';

@Component({
  selector: 'hc-appointment-list',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent, DataTableComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <hc-page-header
      title="Appointments"
      subtitle="Manage appointment schedule"
      [showPrimaryAction]="true"
      primaryActionLabel="Book Appointment"
      primaryActionIcon="event"
      (primaryAction)="onBook()" />

    <hc-data-table
      [columns]="columns"
      [data]="store.appointments()"
      [actions]="actions"
      [isLoading]="store.isLoading()"
      [showPaginator]="false"
      [rowClickable]="true"
      (rowClick)="onRowClick($event)"
      (actionClick)="onAction($event)" />
  `,
  styles: [`:host { display: block; }`],
})
export class AppointmentListComponent implements OnInit {
  readonly store = inject(AppointmentStore);
  private readonly router = inject(Router);

  readonly columns: TableColumn[] = [
    { key: 'appointmentNumber', label: 'Appt #', width: '120px' },
    { key: 'appointmentDate', label: 'Date', type: 'date' },
    { key: 'startTime', label: 'Start' },
    { key: 'endTime', label: 'End' },
    { key: 'appointmentTypeName', label: 'Type' },
    { key: 'appointmentStatusName', label: 'Status' },
    { key: 'isTelemedicine', label: 'Telemedicine', type: 'boolean', width: '110px' },
  ];

  readonly actions: TableAction[] = [
    { key: 'view', label: 'View', icon: 'visibility', color: 'primary' },
  ];

  ngOnInit(): void { this.store.loadAppointments(); }
  onBook(): void { this.router.navigate(['/appointments/book']); }
  onRowClick(row: AppointmentListDto): void { this.router.navigate(['/appointments', row.appointmentId]); }
  onAction(e: { action: string; row: AppointmentListDto }): void {
    if (e.action === 'view') this.router.navigate(['/appointments', e.row.appointmentId]);
  }
}
