import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';

@Component({
  selector: 'hc-invoice-detail',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `<hc-page-header title="Invoice Details" /><p>Invoice detail - full implementation in next phase.</p>`,
})
export class InvoiceDetailComponent {}
