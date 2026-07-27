import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { PageEvent } from '@angular/material/paginator';
import { Sort } from '@angular/material/sort';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { SearchBoxComponent } from '@shared/components/search-box/search-box.component';
import { DataTableComponent } from '@shared/components/data-table/data-table.component';
import { PatientStore } from '@stores/patient.store';
import { TableColumn, TableAction } from '@models/common.model';
import { PatientDto } from '@models/patient.model';

@Component({
  selector: 'hc-patient-list',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent, SearchBoxComponent, DataTableComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="patient-list-page">
      <hc-page-header
        title="Patients"
        subtitle="Manage patient records"
        [showPrimaryAction]="true"
        primaryActionLabel="Add Patient"
        primaryActionIcon="person_add"
        (primaryAction)="onAddPatient()" />

      <hc-search-box
        placeholder="Search patients by name, ID, or phone..."
        (searchChange)="onSearch($event)" />

      <hc-data-table
        [columns]="columns"
        [data]="patientStore.patients()"
        [actions]="actions"
        [isLoading]="patientStore.isLoading()"
        [serverSidePagination]="true"
        [totalCount]="patientStore.totalCount()"
        [pageSize]="patientStore.pageSize()"
        [pageIndex]="patientStore.pageNumber() - 1"
        [rowClickable]="true"
        (rowClick)="onRowClick($event)"
        (pageChange)="onPageChange($event)"
        (sortChange)="onSortChange($event)"
        (actionClick)="onActionClick($event)"
        emptyTitle="No patients found"
        emptyMessage="Start by registering a new patient." />
    </div>
  `,
  styles: [`:host { display: block; }`],
})
export class PatientListComponent implements OnInit {
  readonly patientStore = inject(PatientStore);
  private readonly router = inject(Router);

  readonly columns: TableColumn[] = [
    { key: 'patientNumber', label: 'Patient #', sortable: true, width: '120px' },
    { key: 'firstName', label: 'First Name', sortable: true },
    { key: 'lastName', label: 'Last Name', sortable: true },
    { key: 'genderName', label: 'Gender', sortable: false, width: '100px' },
    { key: 'primaryPhone', label: 'Phone', sortable: false },
    { key: 'email', label: 'Email', sortable: false },
    { key: 'city', label: 'City', sortable: true },
    { key: 'isActive', label: 'Status', type: 'boolean', width: '80px' },
  ];

  readonly actions: TableAction[] = [
    { key: 'view', label: 'View Details', icon: 'visibility', color: 'primary' },
    { key: 'edit', label: 'Edit', icon: 'edit', color: 'primary' },
  ];

  ngOnInit(): void {
    this.patientStore.loadPatients();
  }

  onAddPatient(): void {
    this.router.navigate(['/patients/create']);
  }

  onSearch(term: string): void {
    this.patientStore.setSearchTerm(term);
  }

  onRowClick(patient: PatientDto): void {
    this.router.navigate(['/patients', patient.patientId]);
  }

  onPageChange(event: PageEvent): void {
    this.patientStore.loadPatients({ pageNumber: event.pageIndex + 1, pageSize: event.pageSize });
  }

  onSortChange(sort: Sort): void {
    this.patientStore.loadPatients({ sortColumn: sort.active, sortDirection: sort.direction as 'asc' | 'desc' });
  }

  onActionClick(event: { action: string; row: PatientDto }): void {
    switch (event.action) {
      case 'view':
        this.router.navigate(['/patients', event.row.patientId]);
        break;
      case 'edit':
        this.router.navigate(['/patients', event.row.patientId, 'edit']);
        break;
    }
  }
}
