import { Component, ChangeDetectionStrategy, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';

@Component({
  selector: 'hc-stat-card',
  standalone: true,
  imports: [CommonModule, MatCardModule, MatIconModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <mat-card class="stat-card" (click)="cardClick.emit()" [class.clickable]="clickable()">
      <div class="stat-card-content">
        <div class="stat-icon-wrapper" [style.backgroundColor]="color() + '20'">
          <mat-icon [style.color]="color()">{{ icon() }}</mat-icon>
        </div>
        <div class="stat-info">
          <p class="stat-label">{{ title() }}</p>
          <h3 class="stat-value">{{ value() }}</h3>
          @if (trend() !== undefined) {
            <div class="stat-trend" [class.positive]="trend()! > 0" [class.negative]="trend()! < 0">
              <mat-icon>{{ trend()! > 0 ? 'trending_up' : 'trending_down' }}</mat-icon>
              <span>{{ trend()! > 0 ? '+' : '' }}{{ trend() }}%</span>
              @if (trendLabel()) {
                <span class="trend-label">{{ trendLabel() }}</span>
              }
            </div>
          }
        </div>
      </div>
    </mat-card>
  `,
  styles: [`
    .stat-card {
      border-radius: 12px;
      transition: transform 0.2s, box-shadow 0.2s;

      &.clickable {
        cursor: pointer;
        &:hover {
          transform: translateY(-2px);
          box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }
      }
    }

    .stat-card-content {
      display: flex;
      align-items: center;
      gap: 16px;
      padding: 20px;
    }

    .stat-icon-wrapper {
      display: flex;
      align-items: center;
      justify-content: center;
      width: 48px;
      height: 48px;
      border-radius: 12px;
      flex-shrink: 0;

      mat-icon {
        font-size: 24px;
        width: 24px;
        height: 24px;
      }
    }

    .stat-info { flex: 1; }

    .stat-label {
      font-size: 13px;
      color: var(--text-secondary);
      margin: 0;
      font-weight: 500;
    }

    .stat-value {
      font-size: 24px;
      font-weight: 700;
      color: var(--text-primary);
      margin: 4px 0 0;
    }

    .stat-trend {
      display: flex;
      align-items: center;
      gap: 4px;
      font-size: 12px;
      margin-top: 4px;

      mat-icon { font-size: 16px; width: 16px; height: 16px; }
      &.positive { color: #4caf50; }
      &.negative { color: #f44336; }

      .trend-label {
        color: var(--text-secondary);
        margin-left: 4px;
      }
    }
  `],
})
export class StatCardComponent {
  readonly title = input.required<string>();
  readonly value = input.required<string | number>();
  readonly icon = input.required<string>();
  readonly color = input<string>('#1976d2');
  readonly trend = input<number | undefined>(undefined);
  readonly trendLabel = input<string>('');
  readonly clickable = input<boolean>(false);
  readonly cardClick = output<void>();
}
