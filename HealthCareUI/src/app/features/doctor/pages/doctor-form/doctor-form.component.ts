import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';

@Component({
  selector: 'hc-doctor-form',
  standalone: true,
  imports: [CommonModule, PageHeaderComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <hc-page-header title="Add Doctor" subtitle="Register a new physician" />
    <p>Doctor form - implementation in next phase.</p>
  `,
})
export class DoctorFormComponent {}
