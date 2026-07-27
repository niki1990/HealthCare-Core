import { Injectable, inject, signal, OnDestroy, NgZone } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from './auth.service';
import { LoggerService } from './logger.service';
import { NotificationService } from './notification.service';
import { APP_CONSTANTS, STORAGE_KEYS } from '@constants/app.constants';
import { StorageService } from './storage.service';

@Injectable({ providedIn: 'root' })
export class SessionService implements OnDestroy {
  private readonly authService = inject(AuthService);
  private readonly router = inject(Router);
  private readonly logger = inject(LoggerService);
  private readonly notification = inject(NotificationService);
  private readonly storage = inject(StorageService);
  private readonly ngZone = inject(NgZone);

  readonly isSessionActive = signal<boolean>(true);
  readonly showTimeoutWarning = signal<boolean>(false);
  readonly remainingSeconds = signal<number>(0);

  private activityCheckInterval: ReturnType<typeof setInterval> | null = null;
  private warningTimeout: ReturnType<typeof setTimeout> | null = null;
  private logoutTimeout: ReturnType<typeof setTimeout> | null = null;

  private readonly activityEvents = ['mousedown', 'keydown', 'scroll', 'touchstart'];

  startMonitoring(): void {
    if (!this.authService.isAuthenticated()) {
      return;
    }

    this.updateLastActivity();
    this.setupActivityListeners();
    this.startSessionTimer();
    this.logger.debug('SessionService', 'Session monitoring started');
  }

  stopMonitoring(): void {
    this.removeActivityListeners();
    this.clearTimers();
    this.logger.debug('SessionService', 'Session monitoring stopped');
  }

  extendSession(): void {
    this.showTimeoutWarning.set(false);
    this.updateLastActivity();
    this.startSessionTimer();
    this.logger.debug('SessionService', 'Session extended by user');
  }

  ngOnDestroy(): void {
    this.stopMonitoring();
  }

  private setupActivityListeners(): void {
    this.ngZone.runOutsideAngular(() => {
      this.activityEvents.forEach((event) => {
        document.addEventListener(event, this.onUserActivity, { passive: true });
      });
    });
  }

  private removeActivityListeners(): void {
    this.activityEvents.forEach((event) => {
      document.removeEventListener(event, this.onUserActivity);
    });
  }

  private readonly onUserActivity = (): void => {
    this.updateLastActivity();
  };

  private updateLastActivity(): void {
    this.storage.set(STORAGE_KEYS.LAST_ACTIVITY, new Date().toISOString());
  }

  private startSessionTimer(): void {
    this.clearTimers();

    const timeoutMs = APP_CONSTANTS.SESSION.TIMEOUT_MINUTES * 60 * 1000;
    const warningMs = (APP_CONSTANTS.SESSION.TIMEOUT_MINUTES - APP_CONSTANTS.SESSION.WARNING_BEFORE_TIMEOUT_MINUTES) * 60 * 1000;

    this.ngZone.runOutsideAngular(() => {
      this.warningTimeout = setTimeout(() => {
        this.ngZone.run(() => {
          this.showTimeoutWarning.set(true);
          this.startCountdown();
          this.notification.warning('Your session will expire soon. Click to extend.');
        });
      }, warningMs);

      this.logoutTimeout = setTimeout(() => {
        this.ngZone.run(() => {
          this.handleSessionTimeout();
        });
      }, timeoutMs);

      this.activityCheckInterval = setInterval(() => {
        this.ngZone.run(() => {
          this.checkActivity();
        });
      }, APP_CONSTANTS.SESSION.ACTIVITY_CHECK_INTERVAL);
    });
  }

  private startCountdown(): void {
    const warningSeconds = APP_CONSTANTS.SESSION.WARNING_BEFORE_TIMEOUT_MINUTES * 60;
    this.remainingSeconds.set(warningSeconds);

    const countdownInterval = setInterval(() => {
      const current = this.remainingSeconds();
      if (current <= 0) {
        clearInterval(countdownInterval);
        return;
      }
      this.remainingSeconds.set(current - 1);
    }, 1000);
  }

  private checkActivity(): void {
    const lastActivity = this.storage.get<string>(STORAGE_KEYS.LAST_ACTIVITY);
    if (!lastActivity) {
      return;
    }

    const lastActivityTime = new Date(lastActivity).getTime();
    const now = new Date().getTime();
    const inactiveMs = now - lastActivityTime;
    const timeoutMs = APP_CONSTANTS.SESSION.TIMEOUT_MINUTES * 60 * 1000;

    if (inactiveMs < timeoutMs) {
      this.showTimeoutWarning.set(false);
      this.startSessionTimer();
    }
  }

  private handleSessionTimeout(): void {
    this.isSessionActive.set(false);
    this.showTimeoutWarning.set(false);
    this.stopMonitoring();
    this.logger.info('SessionService', 'Session timed out');
    this.authService.logout();
    this.notification.info('Your session has expired. Please log in again.');
  }

  private clearTimers(): void {
    if (this.activityCheckInterval) {
      clearInterval(this.activityCheckInterval);
      this.activityCheckInterval = null;
    }
    if (this.warningTimeout) {
      clearTimeout(this.warningTimeout);
      this.warningTimeout = null;
    }
    if (this.logoutTimeout) {
      clearTimeout(this.logoutTimeout);
      this.logoutTimeout = null;
    }
  }
}
