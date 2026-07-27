import { Component, ChangeDetectionStrategy, input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';

@Component({
  selector: 'hc-loading-spinner',
  standalone: true,
  imports: [CommonModule, MatProgressSpinnerModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @if (overlay()) {
      <div class="loading-overlay" [class.fullscreen]="fullscreen()">
        <div class="loading-content">
          <mat-spinner [diameter]="diameter()" />
          @if (message()) {
            <p class="loading-message">{{ message() }}</p>
          }
        </div>
      </div>
    } @else {
      <div class="loading-inline">
        <mat-spinner [diameter]="diameter()" />
        @if (message()) {
          <p class="loading-message">{{ message() }}</p>
        }
      </div>
    }
  `,
  styles: [`
    .loading-overlay {
      position: absolute;
      top: 0;
      left: 0;
      right: 0;
      bottom: 0;
      display: flex;
      align-items: center;
      justify-content: center;
      background: rgba(255, 255, 255, 0.8);
      z-index: 1000;
      border-radius: 8px;

      &.fullscreen {
        position: fixed;
        border-radius: 0;
      }
    }

    .loading-content, .loading-inline {
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 16px;
    }

    .loading-inline {
      padding: 32px;
      width: 100%;
    }

    .loading-message {
      font-size: 14px;
      color: var(--text-secondary);
      margin: 0;
    }
  `],
})
export class LoadingSpinnerComponent {
  readonly overlay = input<boolean>(true);
  readonly fullscreen = input<boolean>(false);
  readonly diameter = input<number>(40);
  readonly message = input<string>('');
}
