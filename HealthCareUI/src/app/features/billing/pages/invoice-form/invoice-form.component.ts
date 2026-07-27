import { Component, ChangeDetectionStrategy, inject, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { FormBuilder, FormGroup, FormArray, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { MatSelectModule } from '@angular/material/select';
import { MatDatepickerModule } from '@angular/material/datepicker';
import { MatNativeDateModule } from '@angular/material/core';
import { MatIconModule } from '@angular/material/icon';
import { MatDividerModule } from '@angular/material/divider';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { ApiService } from '@services/api.service';
import { NotificationService } from '@services/notification.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-invoice-form',
  standalone: true,
  imports: [
    CommonModule, ReactiveFormsModule, MatCardModule, MatFormFieldModule,
    MatInputModule, MatButtonModule, MatSelectModule, MatDatepickerModule,
    MatNativeDateModule, MatIconModule, MatDividerModule, PageHeaderComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="invoice-form-page">
      <hc-page-header title="Create Invoice" subtitle="Generate a new patient invoice" [breadcrumbs]="breadcrumbs" />

      <mat-card class="form-card">
        <form [formGroup]="invoiceForm" (ngSubmit)="onSubmit()">
          <div class="form-section">
            <h3>Invoice Details</h3>
            <div class="form-row three-col">
              <mat-form-field>
                <mat-label>Invoice Number</mat-label>
                <input matInput formControlName="invoiceNumber" placeholder="INV-0001">
              </mat-form-field>
              <mat-form-field>
                <mat-label>Invoice Date</mat-label>
                <input matInput [matDatepicker]="invDate" formControlName="invoiceDate">
                <mat-datepicker-toggle matSuffix [for]="invDate" />
                <mat-datepicker #invDate />
              </mat-form-field>
              <mat-form-field>
                <mat-label>Due Date</mat-label>
                <input matInput [matDatepicker]="dueDate" formControlName="dueDate">
                <mat-datepicker-toggle matSuffix [for]="dueDate" />
                <mat-datepicker #dueDate />
              </mat-form-field>
            </div>
            <div class="form-row two-col">
              <mat-form-field>
                <mat-label>Currency</mat-label>
                <mat-select formControlName="currencyCode">
                  <mat-option value="USD">USD - US Dollar</mat-option>
                  <mat-option value="EUR">EUR - Euro</mat-option>
                  <mat-option value="GBP">GBP - British Pound</mat-option>
                </mat-select>
              </mat-form-field>
              <mat-form-field>
                <mat-label>Notes</mat-label>
                <input matInput formControlName="notes" placeholder="Optional notes">
              </mat-form-field>
            </div>
          </div>

          <mat-divider />

          <div class="form-section" formArrayName="lineItems">
            <div class="section-header">
              <h3>Line Items</h3>
              <button mat-stroked-button type="button" (click)="addLineItem()">
                <mat-icon>add</mat-icon> Add Item
              </button>
            </div>

            <div class="line-items-header">
              <span class="col-desc">Description</span>
              <span class="col-qty">Qty</span>
              <span class="col-price">Unit Price</span>
              <span class="col-total">Total</span>
              <span class="col-action"></span>
            </div>

            @for (item of lineItems.controls; track $index; let i = $index) {
              <div class="line-item" [formGroupName]="i">
                <mat-form-field class="col-desc">
                  <input matInput formControlName="description" placeholder="Service description">
                </mat-form-field>
                <mat-form-field class="col-qty">
                  <input matInput type="number" formControlName="quantity" min="1">
                </mat-form-field>
                <mat-form-field class="col-price">
                  <input matInput type="number" formControlName="unitPrice" min="0" step="0.01">
                </mat-form-field>
                <span class="col-total line-total">{{ getLineTotal(i) | currency }}</span>
                <button class="col-action" mat-icon-button color="warn" type="button"
                        (click)="removeLineItem(i)" [disabled]="lineItems.length <= 1">
                  <mat-icon>delete</mat-icon>
                </button>
              </div>
            }
          </div>

          <mat-divider />

          <div class="totals-section">
            <div class="total-row"><span>Subtotal</span><strong>{{ calculateSubtotal() | currency }}</strong></div>
            <div class="total-row"><span>Tax</span><strong>{{ invoiceForm.get('taxAmount')?.value | currency }}</strong></div>
            <div class="total-row"><span>Discount</span><strong>-{{ invoiceForm.get('discountAmount')?.value | currency }}</strong></div>
            <div class="total-row grand-total"><span>Total</span><strong>{{ calculateTotal() | currency }}</strong></div>
          </div>

          <div class="form-actions">
            <button mat-stroked-button type="button" (click)="onCancel()">Cancel</button>
            <button mat-flat-button color="primary" type="submit" [disabled]="invoiceForm.invalid || isSubmitting()">
              Create Invoice
            </button>
          </div>
        </form>
      </mat-card>
    </div>
  `,
  styles: [`
    .form-card { border-radius: 12px; padding: 32px; }
    .form-section { padding: 20px 0; h3 { margin: 0 0 16px; font-size: 16px; font-weight: 600; } }
    .section-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; h3 { margin: 0; } }
    .form-row { display: grid; gap: 16px; margin-bottom: 8px;
      &.two-col { grid-template-columns: 1fr 1fr; }
      &.three-col { grid-template-columns: 1fr 1fr 1fr; }
    }
    .line-items-header, .line-item {
      display: grid;
      grid-template-columns: 3fr 80px 120px 100px 48px;
      gap: 12px;
      align-items: center;
    }
    .line-items-header {
      padding: 8px 0;
      border-bottom: 1px solid var(--border-color);
      margin-bottom: 8px;
      span { font-size: 12px; font-weight: 600; color: var(--text-secondary); text-transform: uppercase; letter-spacing: 0.5px; }
    }
    .line-item {
      padding: 4px 0;
      mat-form-field { width: 100%; }
    }
    .line-total { font-weight: 600; font-size: 14px; text-align: right; }
    .full-width { width: 100%; }
    .totals-section { padding: 20px 0; max-width: 300px; margin-left: auto; }
    .total-row { display: flex; justify-content: space-between; padding: 6px 0; font-size: 14px;
      &.grand-total { border-top: 2px solid var(--border-color); margin-top: 8px; padding-top: 12px; font-size: 18px; }
    }
    .form-actions { display: flex; justify-content: flex-end; gap: 12px; padding-top: 24px; border-top: 1px solid var(--border-color); margin-top: 16px; }
    @media (max-width: 768px) {
      .form-row { &.two-col, &.three-col { grid-template-columns: 1fr; } }
      .line-items-header { display: none; }
      .line-item { grid-template-columns: 1fr; }
    }
  `],
})
export class InvoiceFormComponent implements OnInit {
  private readonly fb = inject(FormBuilder);
  private readonly router = inject(Router);
  private readonly api = inject(ApiService);
  private readonly notification = inject(NotificationService);

  invoiceForm!: FormGroup;
  readonly isSubmitting = signal(false);
  readonly breadcrumbs: BreadcrumbItem[] = [
    { label: 'Billing', route: '/billing', icon: 'receipt_long' },
    { label: 'Create Invoice' },
  ];

  get lineItems(): FormArray {
    return this.invoiceForm.get('lineItems') as FormArray;
  }

  ngOnInit(): void {
    this.invoiceForm = this.fb.group({
      invoiceNumber: ['', Validators.required],
      invoiceDate: [new Date(), Validators.required],
      dueDate: ['', Validators.required],
      currencyCode: ['USD'],
      notes: [''],
      taxAmount: [0],
      discountAmount: [0],
      lineItems: this.fb.array([this.createLineItem()]),
    });
  }

  createLineItem(): FormGroup {
    return this.fb.group({
      description: ['', Validators.required],
      quantity: [1, [Validators.required, Validators.min(1)]],
      unitPrice: [0, [Validators.required, Validators.min(0)]],
    });
  }

  addLineItem(): void {
    this.lineItems.push(this.createLineItem());
  }

  removeLineItem(index: number): void {
    if (this.lineItems.length > 1) {
      this.lineItems.removeAt(index);
    }
  }

  getLineTotal(index: number): number {
    const item = this.lineItems.at(index);
    return (item.get('quantity')?.value || 0) * (item.get('unitPrice')?.value || 0);
  }

  calculateSubtotal(): number {
    return this.lineItems.controls.reduce((sum, item) => {
      return sum + (item.get('quantity')?.value || 0) * (item.get('unitPrice')?.value || 0);
    }, 0);
  }

  calculateTotal(): number {
    const sub = this.calculateSubtotal();
    const tax = this.invoiceForm.get('taxAmount')?.value || 0;
    const discount = this.invoiceForm.get('discountAmount')?.value || 0;
    return sub + tax - discount;
  }

  onSubmit(): void {
    if (this.invoiceForm.invalid) {
      this.invoiceForm.markAllAsTouched();
      return;
    }
    this.isSubmitting.set(true);

    const formValue = this.invoiceForm.value;
    const request = {
      ...formValue,
      invoiceDate: formValue.invoiceDate instanceof Date ? formValue.invoiceDate.toISOString().split('T')[0] : formValue.invoiceDate,
      dueDate: formValue.dueDate instanceof Date ? formValue.dueDate.toISOString().split('T')[0] : formValue.dueDate,
      subTotal: this.calculateSubtotal(),
      totalAmount: this.calculateTotal(),
      insuranceCoveredAmount: 0,
      patientDueAmount: this.calculateTotal(),
      patientId: '00000000-0000-0000-0000-000000000000',
      doctorId: '00000000-0000-0000-0000-000000000000',
      appointmentId: '00000000-0000-0000-0000-000000000000',
      lineItems: formValue.lineItems.map((item: { description: string; quantity: number; unitPrice: number }) => ({
        serviceCodeId: '00000000-0000-0000-0000-000000000000',
        description: item.description,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        discountPercent: 0,
        discountAmount: 0,
        taxAmount: 0,
        lineTotal: item.quantity * item.unitPrice,
      })),
    };

    this.api.post(API_ENDPOINTS.BILLING.BASE, request).subscribe({
      next: () => {
        this.notification.success('Invoice created successfully.');
        this.isSubmitting.set(false);
        this.router.navigate(['/billing']);
      },
      error: () => {
        this.isSubmitting.set(false);
      },
    });
  }

  onCancel(): void {
    this.router.navigate(['/billing']);
  }
}
