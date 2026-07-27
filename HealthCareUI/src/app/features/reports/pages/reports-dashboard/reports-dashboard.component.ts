import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';

@Component({
  selector: 'hc-reports-dashboard',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `<hc-page-header title="Reports" subtitle="Analytics and reporting" /><p>Reports dashboard - full implementation in next phase.</p>`,
})
export class ReportsDashboardComponent {}
