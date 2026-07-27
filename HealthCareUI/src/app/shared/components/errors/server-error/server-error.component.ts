import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';

@Component({
  selector: 'hc-server-error',
  standalone: true,
  imports: [CommonModule, RouterLink, MatButtonModule, MatIconModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="error-page">
      <div class="error-content">
        <mat-icon class="error-icon">cloud_off</mat-icon>
        <h1 class="error-code">500</h1>
        <h2 class="error-title">Server Error</h2>
        <p class="error-message">
          Something went wrong on our end. Our team has been notified and
          we are working on fixing the issue. Please try again later.
        </p>
        <div class="error-actions">
          <button mat-stroked-button (click)="reload()">
            <mat-icon>refresh</mat-icon>
            Try Again
          </button>
          <button mat-flat-button color="primary" routerLink="/dashboard">
            <mat-icon>home</mat-icon>
            Back to Dashboard
          </button>
        </div>
      </div>
    </div>
  `,
  styles: [`
    .error-page {
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      padding: 24px;
      background: var(--bg-primary);
    }

    .error-content {
      text-align: center;
      max-width: 480px;
    }

    .error-icon {
      font-size: 72px;
      width: 72px;
      height: 72px;
      color: #ff9800;
    }

    .error-code {
      font-size: 96px;
      font-weight: 700;
      color: #ff9800;
      margin: 16px 0 0;
      line-height: 1;
    }

    .error-title {
      font-size: 24px;
      font-weight: 600;
      margin: 8px 0 16px;
      color: var(--text-primary);
    }

    .error-message {
      font-size: 14px;
      color: var(--text-secondary);
      margin: 0 0 32px;
      line-height: 1.6;
    }

    .error-actions {
      display: flex;
      gap: 12px;
      justify-content: center;
    }
  `],
})
export class ServerErrorComponent {
  reload(): void {
    window.location.reload();
  }
}
