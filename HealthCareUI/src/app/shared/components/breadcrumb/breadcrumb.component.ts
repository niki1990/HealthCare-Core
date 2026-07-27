import { Component, ChangeDetectionStrategy, input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { MatIconModule } from '@angular/material/icon';
import { BreadcrumbItem } from '@models/common.model';

@Component({
  selector: 'hc-breadcrumb',
  standalone: true,
  imports: [CommonModule, RouterLink, MatIconModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <nav class="breadcrumb" aria-label="Breadcrumb">
      <ol class="breadcrumb-list">
        @for (item of items(); track item.label; let last = $last) {
          <li class="breadcrumb-item" [class.active]="last">
            @if (!last && item.route) {
              <a [routerLink]="item.route" class="breadcrumb-link">
                @if (item.icon) {
                  <mat-icon class="breadcrumb-icon">{{ item.icon }}</mat-icon>
                }
                {{ item.label }}
              </a>
            } @else {
              <span class="breadcrumb-text">
                @if (item.icon) {
                  <mat-icon class="breadcrumb-icon">{{ item.icon }}</mat-icon>
                }
                {{ item.label }}
              </span>
            }
            @if (!last) {
              <mat-icon class="breadcrumb-separator">chevron_right</mat-icon>
            }
          </li>
        }
      </ol>
    </nav>
  `,
  styles: [`
    .breadcrumb { margin-bottom: 8px; }

    .breadcrumb-list {
      display: flex;
      align-items: center;
      list-style: none;
      padding: 0;
      margin: 0;
      flex-wrap: wrap;
    }

    .breadcrumb-item {
      display: flex;
      align-items: center;
      font-size: 13px;

      &.active .breadcrumb-text {
        color: var(--text-primary);
        font-weight: 500;
      }
    }

    .breadcrumb-link {
      display: flex;
      align-items: center;
      color: var(--text-secondary);
      text-decoration: none;
      transition: color 0.2s;

      &:hover { color: var(--color-primary); }
    }

    .breadcrumb-text {
      display: flex;
      align-items: center;
      color: var(--text-secondary);
    }

    .breadcrumb-icon {
      font-size: 16px;
      width: 16px;
      height: 16px;
      margin-right: 4px;
    }

    .breadcrumb-separator {
      font-size: 18px;
      width: 18px;
      height: 18px;
      color: var(--text-secondary);
      margin: 0 4px;
    }
  `],
})
export class BreadcrumbComponent {
  readonly items = input.required<BreadcrumbItem[]>();
}
