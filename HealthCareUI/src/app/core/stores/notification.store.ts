import { Injectable, inject, signal, computed } from '@angular/core';
import { ApiService } from '@services/api.service';
import { LoggerService } from '@services/logger.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { InAppNotificationDto } from '@models/notification.model';

interface NotificationState {
  notifications: InAppNotificationDto[];
  unreadCount: number;
  isLoading: boolean;
  error: string | null;
}

@Injectable({ providedIn: 'root' })
export class NotificationStore {
  private readonly api = inject(ApiService);
  private readonly logger = inject(LoggerService);

  private readonly state = signal<NotificationState>({
    notifications: [],
    unreadCount: 0,
    isLoading: false,
    error: null,
  });

  readonly notifications = computed(() => this.state().notifications);
  readonly unreadCount = computed(() => this.state().unreadCount);
  readonly isLoading = computed(() => this.state().isLoading);
  readonly hasUnread = computed(() => this.state().unreadCount > 0);

  loadNotifications(userId: string): void {
    this.patchState({ isLoading: true });

    this.api.get<InAppNotificationDto[]>(API_ENDPOINTS.NOTIFICATIONS.USER(userId)).subscribe({
      next: (notifications) => {
        const unreadCount = notifications.filter((n) => !n.isRead).length;
        this.patchState({
          notifications,
          unreadCount,
          isLoading: false,
          error: null,
        });
      },
      error: (err) => {
        this.logger.error('NotificationStore', 'Failed to load notifications', err);
        this.patchState({ isLoading: false, error: err.message });
      },
    });
  }

  markAsRead(notificationId: string): void {
    this.api.put<void>(API_ENDPOINTS.NOTIFICATIONS.MARK_READ(notificationId), {}).subscribe({
      next: () => {
        this.state.update((current) => {
          const notifications = current.notifications.map((n) =>
            n.inAppNotificationId === notificationId
              ? { ...n, isRead: true, readAt: new Date().toISOString() }
              : n,
          );
          const unreadCount = notifications.filter((n) => !n.isRead).length;
          return { ...current, notifications, unreadCount };
        });
      },
      error: (err) => {
        this.logger.error('NotificationStore', 'Failed to mark notification as read', err);
      },
    });
  }

  markAllAsRead(_userId: string): void {
    const unreadNotifications = this.state().notifications.filter((n) => !n.isRead);
    unreadNotifications.forEach((n) => {
      this.markAsRead(n.inAppNotificationId);
    });
  }

  private patchState(partial: Partial<NotificationState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
