import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { DataTableComponent } from '@shared/components/data-table/data-table.component';
import { DoctorStore } from '@stores/doctor.store';
import { TableColumn, TableAction } from '@models/common.model';
import { DoctorListDto } from '@models/doctor.model';

@Component({
  selector: 'hc-doctor-list',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent, DataTableComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="doctor-list-page">
      <hc-page-header
        title="Doctors"
        subtitle="Manage physician records"
        [showPrimaryAction]="true"
        primaryActionLabel="Add Doctor"
        primaryActionIcon="person_add"
        (primaryAction)="onAdd()" />

      <hc-data-table
        [columns]="columns"
        [data]="doctorStore.doctors()"
        [actions]="actions"
        [isLoading]="doctorStore.isLoading()"
        [showPaginator]="false"
        [rowClickable]="true"
        (rowClick)="onRowClick($event)"
        (actionClick)="onActionClick($event)" />
    </div>
  `,
  styles: [`:host { display: block; }`],
})
export class DoctorListComponent implements OnInit {
  readonly doctorStore = inject(DoctorStore);
  private readonly router = inject(Router);

  readonly columns: TableColumn[] = [
    { key: 'doctorNumber', label: 'Doctor #', width: '110px' },
    { key: 'firstName', label: 'First Name' },
    { key: 'lastName', label: 'Last Name' },
    { key: 'departmentName', label: 'Department' },
    { key: 'primarySpecialtyName', label: 'Specialty' },
    { key: 'consultationFee', label: 'Fee', type: 'currency', width: '100px' },
    { key: 'isActive', label: 'Active', type: 'boolean', width: '80px' },
  ];

  readonly actions: TableAction[] = [
    { key: 'view', label: 'View', icon: 'visibility', color: 'primary' },
    { key: 'edit', label: 'Edit', icon: 'edit', color: 'primary' },
  ];

  ngOnInit(): void { this.doctorStore.loadDoctors(); }
  onAdd(): void { this.router.navigate(['/doctors/create']); }
  onRowClick(row: DoctorListDto): void { this.router.navigate(['/doctors', row.doctorId]); }
  onActionClick(event: { action: string; row: DoctorListDto }): void {
    if (event.action === 'view') this.router.navigate(['/doctors', event.row.doctorId]);
    if (event.action === 'edit') this.router.navigate(['/doctors', event.row.doctorId]);
  }
}
