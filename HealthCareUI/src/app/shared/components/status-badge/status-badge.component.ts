import { Component, ChangeDetectionStrategy, input, computed } from '@angular/core';
import { CommonModule } from '@angular/common';

type StatusType = 'success' | 'warning' | 'error' | 'info' | 'default' | 'neutral';

const STATUS_MAP: Record<string, StatusType> = {
  active: 'success',
  completed: 'success',
  paid: 'success',
  confirmed: 'success',
  delivered: 'success',
  sent: 'success',
  scheduled: 'info',
  inprogress: 'info',
  pending: 'warning',
  draft: 'neutral',
  partiallypaid: 'warning',
  overdue: 'error',
  cancelled: 'error',
  failed: 'error',
  voided: 'error',
  noshow: 'error',
  inactive: 'neutral',
  expired: 'neutral',
  rescheduled: 'warning',
  checkedin: 'info',
  refunded: 'neutral',
};

@Component({
  selector: 'hc-status-badge',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <span class="status-badge" [class]="badgeClass()">
      {{ displayLabel() }}
    </span>
  `,
  styles: [`
    .status-badge {
      display: inline-flex;
      align-items: center;
      padding: 2px 10px;
      font-size: 12px;
      font-weight: 500;
      border-radius: 12px;
      white-space: nowrap;
      line-height: 1.6;

      &.success { background: #e8f5e9; color: #2e7d32; }
      &.warning { background: #fff3e0; color: #e65100; }
      &.error { background: #ffebee; color: #c62828; }
      &.info { background: #e3f2fd; color: #1565c0; }
      &.neutral { background: #f5f5f5; color: #616161; }
      &.default { background: #eceff1; color: #546e7a; }
    }
  `],
})
export class StatusBadgeComponent {
  readonly status = input.required<string>();
  readonly label = input<string>('');
  readonly type = input<StatusType | ''>('');

  readonly displayLabel = computed(() => {
    if (this.label()) return this.label();
    const statusValue = this.status();
    return statusValue.replace(/([A-Z])/g, ' $1').trim();
  });

  readonly badgeClass = computed(() => {
    if (this.type()) return this.type();
    const key = this.status().toLowerCase().replace(/[\s_-]/g, '');
    return STATUS_MAP[key] || 'default';
  });
}
