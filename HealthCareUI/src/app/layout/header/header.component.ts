import { Component, ChangeDetectionStrategy, input, output, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { MatBadgeModule } from '@angular/material/badge';
import { MatDividerModule } from '@angular/material/divider';
import { MatTooltipModule } from '@angular/material/tooltip';
import { AuthStore } from '@stores/auth.store';
import { NotificationStore } from '@stores/notification.store';
import { ThemeService } from '@services/theme.service';

@Component({
  selector: 'hc-header',
  standalone: true,
  imports: [
    CommonModule, RouterLink, MatToolbarModule, MatButtonModule,
    MatIconModule, MatMenuModule, MatBadgeModule, MatDividerModule,
    MatTooltipModule,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <mat-toolbar class="app-header" role="banner">
      <button mat-icon-button
              (click)="toggleSidebar.emit()"
              aria-label="Toggle navigation"
              matTooltip="Toggle sidebar">
        <mat-icon>menu</mat-icon>
      </button>

      <span class="header-spacer"></span>

      <!-- Theme Toggle -->
      <button mat-icon-button
              (click)="themeService.toggleTheme()"
              [matTooltip]="themeService.isDarkMode() ? 'Switch to light mode' : 'Switch to dark mode'"
              aria-label="Toggle theme">
        <mat-icon>{{ themeService.isDarkMode() ? 'light_mode' : 'dark_mode' }}</mat-icon>
      </button>

      <!-- Notifications -->
      <button mat-icon-button
              [matMenuTriggerFor]="notificationMenu"
              [matBadge]="notificationStore.unreadCount() > 0 ? notificationStore.unreadCount() : null"
              matBadgeColor="warn"
              matBadgeSize="small"
              matTooltip="Notifications"
              aria-label="Notifications">
        <mat-icon>notifications_outlined</mat-icon>
      </button>

      <mat-menu #notificationMenu="matMenu" class="notification-menu">
        <div class="notification-header" (click)="$event.stopPropagation()">
          <h4>Notifications</h4>
          @if (notificationStore.hasUnread()) {
            <button mat-button color="primary" (click)="markAllRead()">
              Mark all read
            </button>
          }
        </div>
        <mat-divider />
        <div class="notification-list" (click)="$event.stopPropagation()">
          @if (notificationStore.notifications().length === 0) {
            <div class="notification-empty">
              <mat-icon>notifications_off</mat-icon>
              <p>No notifications</p>
            </div>
          } @else {
            @for (notification of notificationStore.notifications().slice(0, 5); track notification.inAppNotificationId) {
              <div class="notification-item" [class.unread]="!notification.isRead">
                <mat-icon class="notification-icon">{{ notification.iconType || 'info' }}</mat-icon>
                <div class="notification-content">
                  <p class="notification-title">{{ notification.title }}</p>
                  <p class="notification-message">{{ notification.message }}</p>
                </div>
              </div>
            }
          }
        </div>
        <mat-divider />
        <button mat-menu-item routerLink="/notifications">
          <span class="view-all">View all notifications</span>
        </button>
      </mat-menu>

      <!-- Profile Menu -->
      <button mat-icon-button
              [matMenuTriggerFor]="profileMenu"
              class="profile-button"
              aria-label="User menu">
        <div class="avatar">
          {{ authStore.userInitials() }}
        </div>
      </button>

      <mat-menu #profileMenu="matMenu" xPosition="before">
        <div class="profile-header" (click)="$event.stopPropagation()">
          <div class="avatar avatar-lg">{{ authStore.userInitials() }}</div>
          <div class="profile-info">
            <p class="profile-name">{{ authStore.userFullName() }}</p>
            <p class="profile-email">{{ authStore.user()?.email }}</p>
          </div>
        </div>
        <mat-divider />
        <button mat-menu-item>
          <mat-icon>person</mat-icon>
          <span>My Profile</span>
        </button>
        <button mat-menu-item>
          <mat-icon>settings</mat-icon>
          <span>Settings</span>
        </button>
        <button mat-menu-item>
          <mat-icon>lock</mat-icon>
          <span>Change Password</span>
        </button>
        <mat-divider />
        <button mat-menu-item (click)="logout()">
          <mat-icon color="warn">logout</mat-icon>
          <span>Sign Out</span>
        </button>
      </mat-menu>
    </mat-toolbar>
  `,
  styles: [`
    .app-header {
      position: fixed;
      top: 0;
      right: 0;
      left: 260px;
      height: 64px;
      z-index: 1020;
      background: var(--bg-secondary);
      border-bottom: 1px solid var(--border-color);
      box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
      transition: left 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      display: flex;
      align-items: center;
      padding: 0 16px;
    }

    :host-context(.sidebar-collapsed) .app-header {
      left: 64px;
    }

    .header-spacer { flex: 1; }

    .avatar {
      width: 36px;
      height: 36px;
      border-radius: 50%;
      background: var(--color-primary);
      color: white;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 13px;
      font-weight: 600;

      &.avatar-lg {
        width: 48px;
        height: 48px;
        font-size: 16px;
      }
    }

    .profile-header {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 16px;
    }

    .profile-info {
      min-width: 0;
    }

    .profile-name {
      font-weight: 600;
      font-size: 14px;
      margin: 0;
      color: var(--text-primary);
    }

    .profile-email {
      font-size: 12px;
      color: var(--text-secondary);
      margin: 2px 0 0;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .notification-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 12px 16px;

      h4 {
        margin: 0;
        font-size: 16px;
        font-weight: 600;
      }
    }

    .notification-list {
      max-height: 320px;
      overflow-y: auto;
    }

    .notification-item {
      display: flex;
      align-items: flex-start;
      gap: 12px;
      padding: 12px 16px;
      border-bottom: 1px solid var(--border-color);
      cursor: pointer;

      &:hover { background: var(--bg-hover); }
      &.unread { background: rgba(25, 118, 210, 0.04); }
      &:last-child { border-bottom: none; }
    }

    .notification-icon {
      color: var(--color-primary);
      margin-top: 2px;
    }

    .notification-content {
      flex: 1;
      min-width: 0;
    }

    .notification-title {
      font-size: 13px;
      font-weight: 500;
      margin: 0;
      color: var(--text-primary);
    }

    .notification-message {
      font-size: 12px;
      color: var(--text-secondary);
      margin: 2px 0 0;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .notification-empty {
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 32px 16px;
      color: var(--text-secondary);

      mat-icon { font-size: 40px; width: 40px; height: 40px; margin-bottom: 8px; }
      p { margin: 0; font-size: 13px; }
    }

    .view-all {
      text-align: center;
      width: 100%;
      display: block;
      color: var(--color-primary);
      font-weight: 500;
    }

    @media (max-width: 991px) {
      .app-header { left: 0; }
    }
  `],
})
export class HeaderComponent {
  readonly sidebarCollapsed = input<boolean>(false);
  readonly toggleSidebar = output<void>();

  readonly authStore = inject(AuthStore);
  readonly notificationStore = inject(NotificationStore);
  readonly themeService = inject(ThemeService);

  markAllRead(): void {
    const userId = this.authStore.user()?.userId;
    if (userId) {
      this.notificationStore.markAllAsRead(userId);
    }
  }

  logout(): void {
    this.authStore.logout();
  }
}
