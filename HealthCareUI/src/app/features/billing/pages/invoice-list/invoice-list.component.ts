import { Component, ChangeDetectionStrategy, inject, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { MatChipsModule } from '@angular/material/chips';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { SearchBoxComponent } from '@shared/components/search-box/search-box.component';
import { DataTableComponent } from '@shared/components/data-table/data-table.component';
import { ApiService } from '@services/api.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { TableColumn, TableAction } from '@models/common.model';
import { InvoiceListDto } from '@models/billing.model';

@Component({
  selector: 'hc-invoice-list',
  standalone: true,
  imports: [
    CommonModule, MatCardModule, MatIconModule, MatButtonModule, MatChipsModule,
    PageHeaderComponent, SearchBoxComponent, DataTableComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="invoice-list-page">
      <hc-page-header
        title="Billing & Invoices"
        subtitle="Manage patient invoices and payments"
        [showPrimaryAction]="true"
        primaryActionLabel="Create Invoice"
        primaryActionIcon="add"
        (primaryAction)="onCreate()" />

      <!-- Summary Cards -->
      <div class="summary-cards">
        <mat-card class="summary-card">
          <mat-icon class="summary-icon paid">payments</mat-icon>
          <div class="summary-info">
            <span class="summary-value">{{ totalPaid() | currency }}</span>
            <span class="summary-label">Total Paid</span>
          </div>
        </mat-card>
        <mat-card class="summary-card">
          <mat-icon class="summary-icon pending">pending</mat-icon>
          <div class="summary-info">
            <span class="summary-value">{{ totalPending() | currency }}</span>
            <span class="summary-label">Pending</span>
          </div>
        </mat-card>
        <mat-card class="summary-card">
          <mat-icon class="summary-icon overdue">warning</mat-icon>
          <div class="summary-info">
            <span class="summary-value">{{ totalOverdue() | currency }}</span>
            <span class="summary-label">Overdue</span>
          </div>
        </mat-card>
      </div>

      <hc-search-box
        placeholder="Search invoices by number, patient, or status..."
        (searchChange)="onSearch($event)" />

      <hc-data-table
        [columns]="columns"
        [data]="filteredInvoices()"
        [actions]="actions"
        [isLoading]="isLoading()"
        [showPaginator]="true"
        [totalCount]="filteredInvoices().length"
        [rowClickable]="true"
        (rowClick)="onRowClick($event)"
        (actionClick)="onAction($event)"
        emptyTitle="No invoices found"
        emptyMessage="Create your first invoice to get started." />
    </div>
  `,
  styles: [`
    .summary-cards {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
      gap: 16px;
      margin-bottom: 20px;
    }
    .summary-card {
      display: flex; align-items: center; gap: 12px;
      padding: 16px 20px; border-radius: 10px;
    }
    .summary-icon {
      font-size: 32px; width: 32px; height: 32px;
      &.paid { color: #4caf50; }
      &.pending { color: #ff9800; }
      &.overdue { color: #f44336; }
    }
    .summary-info { display: flex; flex-direction: column; }
    .summary-value { font-size: 20px; font-weight: 700; color: var(--text-primary); }
    .summary-label { font-size: 12px; color: var(--text-secondary); }
  `],
})
export class InvoiceListComponent implements OnInit {
  private readonly api = inject(ApiService);
  private readonly router = inject(Router);

  readonly invoices = signal<InvoiceListDto[]>([]);
  readonly filteredInvoices = signal<InvoiceListDto[]>([]);
  readonly isLoading = signal<boolean>(false);
  readonly totalPaid = signal<number>(0);
  readonly totalPending = signal<number>(0);
  readonly totalOverdue = signal<number>(0);

  readonly columns: TableColumn[] = [
    { key: 'invoiceNumber', label: 'Invoice #', sortable: true, width: '130px' },
    { key: 'invoiceDate', label: 'Date', type: 'date', sortable: true },
    { key: 'dueDate', label: 'Due Date', type: 'date', sortable: true },
    { key: 'totalAmount', label: 'Total', type: 'currency', sortable: true, width: '110px' },
    { key: 'paidAmount', label: 'Paid', type: 'currency', width: '110px' },
    { key: 'outstandingAmount', label: 'Balance', type: 'currency', width: '110px' },
    { key: 'status', label: 'Status', width: '120px' },
  ];

  readonly actions: TableAction[] = [
    { key: 'view', label: 'View Details', icon: 'visibility', color: 'primary' },
    { key: 'print', label: 'Print', icon: 'print' },
  ];

  ngOnInit(): void {
    this.loadInvoices();
  }

  private loadInvoices(): void {
    this.isLoading.set(true);
    this.api.get<InvoiceListDto[]>(API_ENDPOINTS.BILLING.BASE).subscribe({
      next: (invoices) => {
        this.invoices.set(invoices);
        this.filteredInvoices.set(invoices);
        this.calculateTotals(invoices);
        this.isLoading.set(false);
      },
      error: () => {
        this.isLoading.set(false);
      },
    });
  }

  private calculateTotals(invoices: InvoiceListDto[]): void {
    this.totalPaid.set(invoices.filter((i) => i.status === 'Paid').reduce((sum, i) => sum + i.totalAmount, 0));
    this.totalPending.set(invoices.filter((i) => i.status === 'Pending' || i.status === 'Sent').reduce((sum, i) => sum + (i.outstandingAmount || 0), 0));
    this.totalOverdue.set(invoices.filter((i) => i.status === 'Overdue').reduce((sum, i) => sum + (i.outstandingAmount || 0), 0));
  }

  onSearch(term: string): void {
    if (!term) {
      this.filteredInvoices.set(this.invoices());
      return;
    }
    const lower = term.toLowerCase();
    this.filteredInvoices.set(
      this.invoices().filter((i) =>
        i.invoiceNumber.toLowerCase().includes(lower) ||
        i.status.toLowerCase().includes(lower)
      ),
    );
  }

  onCreate(): void { this.router.navigate(['/billing/create']); }
  onRowClick(invoice: InvoiceListDto): void { this.router.navigate(['/billing', invoice.invoiceId]); }
  onAction(event: { action: string; row: InvoiceListDto }): void {
    if (event.action === 'view') this.router.navigate(['/billing', event.row.invoiceId]);
  }
}
