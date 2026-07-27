import { Component, ChangeDetectionStrategy, inject, OnInit, signal, computed } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { MatTabsModule } from '@angular/material/tabs';
import { MatBadgeModule } from '@angular/material/badge';
import { MatDividerModule } from '@angular/material/divider';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { EmptyStateComponent } from '@shared/components/empty-state/empty-state.component';
import { NotificationStore } from '@stores/notification.store';
import { AuthStore } from '@stores/auth.store';
import { InAppNotificationDto } from '@models/notification.model';
import { RelativeTimePipe } from '@shared/pipes/relative-time.pipe';

@Component({
  selector: 'hc-notification-list',
  standalone: true,
  imports: [
    CommonModule, MatCardModule, MatIconModule, MatButtonModule,
    MatTabsModule, MatBadgeModule, MatDividerModule,
    PageHeaderComponent, EmptyStateComponent, RelativeTimePipe,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="notification-page">
      <hc-page-header title="Notifications" subtitle="Stay updated with your latest activity">
        @if (notificationStore.hasUnread()) {
          <button mat-stroked-button (click)="markAllRead()">
            <mat-icon>done_all</mat-icon>
            Mark All as Read
          </button>
        }
      </hc-page-header>

      <mat-tab-group (selectedIndexChange)="onTabChange($event)">
        <mat-tab>
          <ng-template mat-tab-label>
            All
            @if (notificationStore.notifications().length > 0) {
              <span class="tab-count">{{ notificationStore.notifications().length }}</span>
            }
          </ng-template>
        </mat-tab>
        <mat-tab>
          <ng-template mat-tab-label>
            Unread
            @if (notificationStore.unreadCount() > 0) {
              <span class="tab-count unread">{{ notificationStore.unreadCount() }}</span>
            }
          </ng-template>
        </mat-tab>
        <mat-tab label="Read" />
      </mat-tab-group>

      <div class="notification-container">
        @if (displayedNotifications().length === 0) {
          <hc-empty-state
            icon="notifications_off"
            title="No notifications"
            message="You're all caught up! New notifications will appear here." />
        } @else {
          <mat-card class="notification-card">
            @for (notification of displayedNotifications(); track notification.inAppNotificationId; let last = $last) {
              <div class="notification-item" [class.unread]="!notification.isRead"
                   (click)="markAsRead(notification)">
                <div class="notification-icon-wrapper" [class.unread]="!notification.isRead">
                  <mat-icon>{{ notification.iconType || 'notifications' }}</mat-icon>
                </div>
                <div class="notification-content">
                  <div class="notification-header">
                    <h4 class="notification-title">{{ notification.title }}</h4>
                    <span class="notification-time">{{ notification.createdDate | relativeTime }}</span>
                  </div>
                  <p class="notification-message">{{ notification.message }}</p>
                  @if (notification.actionUrl) {
                    <a class="notification-action" [href]="notification.actionUrl">View Details</a>
                  }
                </div>
                @if (!notification.isRead) {
                  <div class="unread-indicator"></div>
                }
              </div>
              @if (!last) {
                <mat-divider />
              }
            }
          </mat-card>
        }
      </div>
    </div>
  `,
  styles: [`
    .tab-count {
      display: inline-flex; align-items: center; justify-content: center;
      min-width: 20px; height: 20px; padding: 0 6px;
      border-radius: 10px; font-size: 11px; font-weight: 600;
      background: #e0e0e0; color: #616161; margin-left: 6px;

      &.unread { background: #1976d2; color: white; }
    }

    .notification-container { margin-top: 20px; }
    .notification-card { border-radius: 12px; overflow: hidden; }

    .notification-item {
      display: flex; align-items: flex-start; gap: 16px;
      padding: 16px 20px; cursor: pointer; transition: background 0.15s;

      &:hover { background: var(--bg-hover); }
      &.unread { background: rgba(25, 118, 210, 0.03); }
    }

    .notification-icon-wrapper {
      width: 40px; height: 40px; border-radius: 50%;
      display: flex; align-items: center; justify-content: center;
      background: #f5f5f5; flex-shrink: 0;

      mat-icon { font-size: 20px; width: 20px; height: 20px; color: #757575; }
      &.unread { background: rgba(25, 118, 210, 0.1); mat-icon { color: #1976d2; } }
    }

    .notification-content { flex: 1; min-width: 0; }
    .notification-header { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
    .notification-title { margin: 0; font-size: 14px; font-weight: 500; }
    .notification-time { font-size: 12px; color: var(--text-secondary); white-space: nowrap; }
    .notification-message { margin: 4px 0 0; font-size: 13px; color: var(--text-secondary); line-height: 1.4; }
    .notification-action { font-size: 12px; color: var(--color-primary); font-weight: 500; display: inline-block; margin-top: 6px; }
    .unread-indicator { width: 8px; height: 8px; border-radius: 50%; background: #1976d2; flex-shrink: 0; margin-top: 6px; }
  `],
})
export class NotificationListComponent implements OnInit {
  readonly notificationStore = inject(NotificationStore);
  private readonly authStore = inject(AuthStore);

  readonly activeTab = signal<number>(0);

  readonly displayedNotifications = computed(() => {
    const all = this.notificationStore.notifications();
    switch (this.activeTab()) {
      case 1: return all.filter((n) => !n.isRead);
      case 2: return all.filter((n) => n.isRead);
      default: return all;
    }
  });

  ngOnInit(): void {
    const userId = this.authStore.user()?.userId;
    if (userId) {
      this.notificationStore.loadNotifications(userId);
    }
  }

  onTabChange(index: number): void {
    this.activeTab.set(index);
  }

  markAsRead(notification: InAppNotificationDto): void {
    if (!notification.isRead) {
      this.notificationStore.markAsRead(notification.inAppNotificationId);
    }
  }

  markAllRead(): void {
    const userId = this.authStore.user()?.userId;
    if (userId) {
      this.notificationStore.markAllAsRead(userId);
    }
  }
}
