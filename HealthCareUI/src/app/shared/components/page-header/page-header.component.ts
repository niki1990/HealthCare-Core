import { Component, ChangeDetectionStrategy, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { BreadcrumbComponent } from '../breadcrumb/breadcrumb.component';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-page-header',
  standalone: true,
  imports: [CommonModule, MatButtonModule, MatIconModule, BreadcrumbComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="page-header-container">
      @if (breadcrumbs().length > 0) {
        <hc-breadcrumb [items]="breadcrumbs()" />
      }
      <div class="page-header-content">
        <div class="page-header-info">
          <h1 class="page-title">{{ title() }}</h1>
          @if (subtitle()) {
            <p class="page-subtitle">{{ subtitle() }}</p>
          }
        </div>
        <div class="page-header-actions">
          <ng-content />
          @if (showPrimaryAction()) {
            <button
              mat-flat-button
              color="primary"
              (click)="primaryAction.emit()"
              [attr.aria-label]="primaryActionLabel()">
              @if (primaryActionIcon()) {
                <mat-icon>{{ primaryActionIcon() }}</mat-icon>
              }
              {{ primaryActionLabel() }}
            </button>
          }
        </div>
      </div>
    </div>
  `,
  styles: [`
    .page-header-container {
      margin-bottom: 24px;
    }

    .page-header-content {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 16px;
    }

    .page-title {
      font-size: 24px;
      font-weight: 600;
      margin: 0;
      color: var(--text-primary);
    }

    .page-subtitle {
      font-size: 14px;
      color: var(--text-secondary);
      margin: 4px 0 0;
    }

    .page-header-actions {
      display: flex;
      align-items: center;
      gap: 8px;
    }
  `],
})
export class PageHeaderComponent {
  readonly title = input.required<string>();
  readonly subtitle = input<string>('');
  readonly breadcrumbs = input<BreadcrumbItem[]>([]);
  readonly showPrimaryAction = input<boolean>(false);
  readonly primaryActionLabel = input<string>('Add');
  readonly primaryActionIcon = input<string>('add');
  readonly primaryAction = output<void>();
}
