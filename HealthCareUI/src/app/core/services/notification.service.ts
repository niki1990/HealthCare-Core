import { Injectable, inject } from '@angular/core';
import { MatSnackBar } from '@angular/material/snack-bar';
import { APP_CONSTANTS } from '@constants/app.constants';

export type NotificationType = 'success' | 'error' | 'warning' | 'info';

@Injectable({ providedIn: 'root' })
export class NotificationService {
  private readonly snackBar = inject(MatSnackBar);

  success(message: string, action = 'Close'): void {
    this.show(message, action, 'success', APP_CONSTANTS.TOAST.SUCCESS_DURATION);
  }

  error(message: string, action = 'Close'): void {
    this.show(message, action, 'error', APP_CONSTANTS.TOAST.ERROR_DURATION);
  }

  warning(message: string, action = 'Close'): void {
    this.show(message, action, 'warning', APP_CONSTANTS.TOAST.DURATION);
  }

  info(message: string, action = 'Close'): void {
    this.show(message, action, 'info', APP_CONSTANTS.TOAST.DURATION);
  }

  private show(message: string, action: string, type: NotificationType, duration: number): void {
    this.snackBar.open(message, action, {
      duration,
      horizontalPosition: 'end',
      verticalPosition: 'top',
      panelClass: [`snackbar-${type}`],
    });
  }
}
