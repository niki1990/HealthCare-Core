import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';

@Component({
  selector: 'hc-admin-dashboard',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `<hc-page-header title="Administration" subtitle="System administration" /><p>Admin dashboard - full implementation in next phase.</p>`,
})
export class AdminDashboardComponent {}
