import { Component, ChangeDetectionStrategy, input, output, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { MatListModule } from '@angular/material/list';
import { MatIconModule } from '@angular/material/icon';
import { MatTooltipModule } from '@angular/material/tooltip';
import { MatButtonModule } from '@angular/material/button';
import { AuthStore } from '@stores/auth.store';
import { MenuItem } from '@models/common.model';

@Component({
  selector: 'hc-sidebar',
  standalone: true,
  imports: [
    CommonModule, RouterLink, RouterLinkActive,
    MatListModule, MatIconModule, MatTooltipModule, MatButtonModule,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <aside class="sidebar" [class.collapsed]="collapsed()" role="navigation"
           aria-label="Main navigation">
      <div class="sidebar-header">
        @if (!collapsed()) {
          <div class="logo">
            <mat-icon class="logo-icon">local_hospital</mat-icon>
            <span class="logo-text">HealthCare</span>
          </div>
        } @else {
          <div class="logo-mini">
            <mat-icon class="logo-icon">local_hospital</mat-icon>
          </div>
        }
      </div>

      <nav class="sidebar-nav">
        <mat-nav-list>
          @for (item of menuItems; track item.label) {
            @if (item.divider) {
              <div class="nav-divider"></div>
            } @else if (isItemVisible(item)) {
              <a mat-list-item
                 [routerLink]="item.route"
                 routerLinkActive="active"
                 [routerLinkActiveOptions]="{ exact: item.route === '/dashboard' }"
                 [matTooltip]="collapsed() ? item.label : ''"
                 matTooltipPosition="right"
                 class="nav-item">
                <mat-icon matListItemIcon>{{ item.icon }}</mat-icon>
                @if (!collapsed()) {
                  <ng-container matListItemTitle>
                    <span>{{ item.label }}</span>
                  </ng-container>
                }
                @if (!collapsed() && item.badge) {
                  <span class="nav-badge" [style.backgroundColor]="item.badgeColor || '#1976d2'">
                    {{ item.badge }}
                  </span>
                }
              </a>
            }
          }
        </mat-nav-list>
      </nav>

      <div class="sidebar-footer">
        <button mat-icon-button
                (click)="collapsedChange.emit(!collapsed())"
                [matTooltip]="collapsed() ? 'Expand sidebar' : 'Collapse sidebar'"
                aria-label="Toggle sidebar">
          <mat-icon>{{ collapsed() ? 'chevron_right' : 'chevron_left' }}</mat-icon>
        </button>
      </div>
    </aside>
  `,
  styles: [`
    .sidebar {
      position: fixed;
      top: 0;
      left: 0;
      height: 100vh;
      width: 260px;
      background: var(--bg-secondary);
      border-right: 1px solid var(--border-color);
      display: flex;
      flex-direction: column;
      transition: width 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      z-index: 1030;
      overflow: hidden;

      &.collapsed {
        width: 64px;
      }
    }

    .sidebar-header {
      padding: 16px;
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 64px;
      border-bottom: 1px solid var(--border-color);
    }

    .logo {
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .logo-icon {
      color: var(--color-primary);
      font-size: 28px;
      width: 28px;
      height: 28px;
    }

    .logo-text {
      font-size: 18px;
      font-weight: 700;
      color: var(--text-primary);
      white-space: nowrap;
    }

    .logo-mini {
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .sidebar-nav {
      flex: 1;
      overflow-y: auto;
      overflow-x: hidden;
      padding: 8px 0;

      &::-webkit-scrollbar {
        width: 4px;
      }
      &::-webkit-scrollbar-thumb {
        background: var(--text-disabled);
        border-radius: 2px;
      }
    }

    .nav-item {
      margin: 2px 8px;
      border-radius: 8px;
      height: 44px;

      &.active {
        background: rgba(25, 118, 210, 0.1);
        color: var(--color-primary);

        mat-icon { color: var(--color-primary); }
      }

      &:hover:not(.active) {
        background: var(--bg-hover);
      }
    }

    .nav-badge {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      min-width: 20px;
      height: 20px;
      padding: 0 6px;
      border-radius: 10px;
      font-size: 11px;
      font-weight: 600;
      color: white;
      margin-left: auto;
    }

    .nav-divider {
      height: 1px;
      background: var(--border-color);
      margin: 8px 16px;
    }

    .sidebar-footer {
      padding: 12px;
      border-top: 1px solid var(--border-color);
      display: flex;
      justify-content: center;
    }

    @media (max-width: 991px) {
      .sidebar {
        transform: translateX(-100%);
        &.collapsed { transform: translateX(-100%); }
      }
    }
  `],
})
export class SidebarComponent {
  readonly collapsed = input<boolean>(false);
  readonly collapsedChange = output<boolean>();

  private readonly authStore = inject(AuthStore);

  readonly menuItems: MenuItem[] = [
    { label: 'Dashboard', icon: 'dashboard', route: '/dashboard', roles: [] },
    { label: 'Patients', icon: 'people', route: '/patients', roles: [] },
    { label: 'Doctors', icon: 'medical_services', route: '/doctors', roles: [] },
    { label: 'Appointments', icon: 'event', route: '/appointments', roles: [] },
    { label: 'Billing', icon: 'receipt_long', route: '/billing', roles: [] },
    { label: '', icon: '', divider: true, roles: [] },
    { label: 'Notifications', icon: 'notifications', route: '/notifications', roles: [] },
    { label: 'Reports', icon: 'analytics', route: '/reports', roles: [] },
    { label: '', icon: '', divider: true, roles: [] },
    { label: 'Administration', icon: 'admin_panel_settings', route: '/admin', roles: ['Admin'] },
  ];

  isItemVisible(item: MenuItem): boolean {
    if (!item.roles || item.roles.length === 0) return true;
    return this.authStore.userRoles().some((r) => item.roles!.includes(r));
  }
}
