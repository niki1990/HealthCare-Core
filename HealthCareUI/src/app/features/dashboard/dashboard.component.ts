import { Component, ChangeDetectionStrategy, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { MatCardModule } from '@angular/material/card';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { MatDividerModule } from '@angular/material/divider';
import { MatListModule } from '@angular/material/list';
import { MatChipsModule } from '@angular/material/chips';
import { PageHeaderComponent } from '@shared/components/page-header/page-header.component';
import { StatCardComponent } from '@shared/components/card/stat-card.component';
import { LoadingSpinnerComponent } from '@shared/components/loading-spinner/loading-spinner.component';
import { StatusBadgeComponent } from '@shared/components/status-badge/status-badge.component';
import { DashboardStore } from '@stores/dashboard.store';
import { AppointmentStore } from '@stores/appointment.store';
import { AuthStore } from '@stores/auth.store';
import { NotificationStore } from '@stores/notification.store';
import { AppointmentListDto } from '@models/appointment.model';

@Component({
  selector: 'hc-dashboard',
  standalone: true,
  imports: [
    CommonModule, RouterLink, MatCardModule, MatIconModule, MatButtonModule,
    MatDividerModule, MatListModule, MatChipsModule,
    PageHeaderComponent, StatCardComponent, LoadingSpinnerComponent, StatusBadgeComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="dashboard-page">
      <hc-page-header
        title="Dashboard"
        [subtitle]="'Welcome back, ' + authStore.userFullName()" />

      @if (dashboardStore.isLoading()) {
        <hc-loading-spinner [overlay]="false" message="Loading dashboard data..." />
      } @else {
        <!-- KPI Cards -->
        <div class="stats-grid">
          @for (card of dashboardStore.dashboardCards(); track card.title) {
            <hc-stat-card
              [title]="card.title"
              [value]="card.value"
              [icon]="card.icon"
              [color]="card.color"
              [clickable]="true"
              (cardClick)="navigateTo(card.route)" />
          }
        </div>

        <div class="dashboard-grid">
          <!-- Today's Appointments -->
          <mat-card class="dashboard-card">
            <div class="card-header">
              <div class="card-header-left">
                <mat-icon class="card-icon">event_note</mat-icon>
                <h3>Today's Appointments</h3>
              </div>
              <button mat-button color="primary" routerLink="/appointments">
                View All
              </button>
            </div>
            <mat-divider />
            <div class="card-body">
              @if (appointmentStore.todayAppointments().length === 0) {
                <div class="empty-card">
                  <mat-icon>event_available</mat-icon>
                  <p>No appointments scheduled for today</p>
                </div>
              } @else {
                <div class="appointment-timeline">
                  @for (apt of appointmentStore.todayAppointments().slice(0, 8); track apt.appointmentId) {
                    <div class="timeline-item" (click)="viewAppointment(apt)">
                      <div class="timeline-time">
                        <span class="time-start">{{ apt.startTime }}</span>
                        <span class="time-end">{{ apt.endTime }}</span>
                      </div>
                      <div class="timeline-divider">
                        <div class="timeline-dot" [class.telemedicine]="apt.isTelemedicine"></div>
                        <div class="timeline-line"></div>
                      </div>
                      <div class="timeline-content">
                        <span class="timeline-title">{{ apt.appointmentTypeName || 'General Consultation' }}</span>
                        <span class="timeline-subtitle">
                          {{ apt.appointmentNumber }}
                          @if (apt.roomNumber) {
                            &middot; Room {{ apt.roomNumber }}
                          }
                          @if (apt.isTelemedicine) {
                            &middot; <mat-icon class="inline-icon">videocam</mat-icon> Telemedicine
                          }
                        </span>
                        <hc-status-badge [status]="apt.appointmentStatusName || 'Scheduled'" />
                      </div>
                    </div>
                  }
                </div>
              }
            </div>
          </mat-card>

          <!-- Right Column -->
          <div class="right-column">
            <!-- Quick Actions -->
            <mat-card class="dashboard-card">
              <div class="card-header">
                <div class="card-header-left">
                  <mat-icon class="card-icon">flash_on</mat-icon>
                  <h3>Quick Actions</h3>
                </div>
              </div>
              <mat-divider />
              <div class="card-body">
                <div class="quick-actions-grid">
                  <button class="action-btn" routerLink="/appointments/book">
                    <mat-icon>event</mat-icon>
                    <span>Book Appointment</span>
                  </button>
                  <button class="action-btn" routerLink="/patients/create">
                    <mat-icon>person_add</mat-icon>
                    <span>Register Patient</span>
                  </button>
                  <button class="action-btn" routerLink="/billing/create">
                    <mat-icon>receipt_long</mat-icon>
                    <span>Create Invoice</span>
                  </button>
                  <button class="action-btn" routerLink="/doctors">
                    <mat-icon>search</mat-icon>
                    <span>Find Doctor</span>
                  </button>
                </div>
              </div>
            </mat-card>

            <!-- Recent Notifications -->
            <mat-card class="dashboard-card">
              <div class="card-header">
                <div class="card-header-left">
                  <mat-icon class="card-icon">notifications</mat-icon>
                  <h3>Notifications</h3>
                  @if (notificationStore.hasUnread()) {
                    <mat-chip class="notification-chip">{{ notificationStore.unreadCount() }}</mat-chip>
                  }
                </div>
                <button mat-button color="primary" routerLink="/notifications">
                  View All
                </button>
              </div>
              <mat-divider />
              <div class="card-body">
                @if (notificationStore.notifications().length === 0) {
                  <div class="empty-card small">
                    <mat-icon>notifications_off</mat-icon>
                    <p>No new notifications</p>
                  </div>
                } @else {
                  <mat-nav-list class="notification-list">
                    @for (n of notificationStore.notifications().slice(0, 5); track n.inAppNotificationId) {
                      <mat-list-item [class.unread]="!n.isRead">
                        <mat-icon matListItemIcon [class.unread-icon]="!n.isRead">
                          {{ n.iconType || 'info' }}
                        </mat-icon>
                        <span matListItemTitle>{{ n.title }}</span>
                        <span matListItemLine class="notification-msg">{{ n.message }}</span>
                      </mat-list-item>
                    }
                  </mat-nav-list>
                }
              </div>
            </mat-card>
          </div>
        </div>
      }
    </div>
  `,
  styles: [`
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
      gap: 20px;
      margin-bottom: 24px;
    }

    .dashboard-grid {
      display: grid;
      grid-template-columns: 1.5fr 1fr;
      gap: 20px;

      @media (max-width: 1199px) { grid-template-columns: 1fr; }
    }

    .right-column {
      display: flex;
      flex-direction: column;
      gap: 20px;
    }

    .dashboard-card {
      border-radius: 12px;
      overflow: hidden;
    }

    .card-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 16px 20px;
    }

    .card-header-left {
      display: flex;
      align-items: center;
      gap: 10px;

      h3 { margin: 0; font-size: 16px; font-weight: 600; }
    }

    .card-icon { color: var(--color-primary); }
    .card-body { padding: 16px 20px; }

    .empty-card {
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 32px 16px;
      color: var(--text-secondary);

      mat-icon { font-size: 40px; width: 40px; height: 40px; margin-bottom: 8px; opacity: 0.5; }
      p { margin: 0; font-size: 13px; }

      &.small { padding: 20px 16px; mat-icon { font-size: 32px; width: 32px; height: 32px; } }
    }

    /* Timeline */
    .appointment-timeline {
      display: flex;
      flex-direction: column;
    }

    .timeline-item {
      display: flex;
      gap: 12px;
      padding: 10px 0;
      cursor: pointer;
      border-radius: 8px;
      transition: background 0.15s;

      &:hover { background: var(--bg-hover); margin: 0 -8px; padding: 10px 8px; }
    }

    .timeline-time {
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      min-width: 52px;
      font-size: 12px;

      .time-start { font-weight: 600; color: var(--text-primary); }
      .time-end { color: var(--text-secondary); }
    }

    .timeline-divider {
      display: flex;
      flex-direction: column;
      align-items: center;
      padding-top: 4px;
    }

    .timeline-dot {
      width: 10px; height: 10px;
      border-radius: 50%;
      background: var(--color-primary);
      flex-shrink: 0;

      &.telemedicine { background: #4caf50; }
    }

    .timeline-line {
      width: 2px;
      flex: 1;
      background: var(--border-color);
      margin-top: 4px;
    }

    .timeline-content {
      display: flex;
      flex-direction: column;
      gap: 3px;
      flex: 1;
      min-width: 0;
    }

    .timeline-title {
      font-size: 14px;
      font-weight: 500;
      color: var(--text-primary);
    }

    .timeline-subtitle {
      font-size: 12px;
      color: var(--text-secondary);
      display: flex;
      align-items: center;
      gap: 4px;

      .inline-icon { font-size: 14px; width: 14px; height: 14px; }
    }

    /* Quick Actions */
    .quick-actions-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 12px;
    }

    .action-btn {
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 8px;
      padding: 16px 12px;
      border: 1px solid var(--border-color);
      border-radius: 10px;
      cursor: pointer;
      transition: all 0.2s;
      background: var(--bg-card);

      &:hover {
        border-color: var(--color-primary);
        background: rgba(25, 118, 210, 0.04);
        transform: translateY(-1px);
      }

      mat-icon { color: var(--color-primary); font-size: 24px; width: 24px; height: 24px; }
      span { font-size: 12px; font-weight: 500; color: var(--text-primary); text-align: center; }
    }

    /* Notifications */
    .notification-chip {
      min-height: 20px;
      font-size: 11px;
    }

    .notification-list {
      padding: 0;

      mat-list-item {
        border-radius: 8px;
        margin-bottom: 4px;

        &.unread { background: rgba(25, 118, 210, 0.04); }
      }
    }

    .unread-icon { color: var(--color-primary); }

    .notification-msg {
      font-size: 12px;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }
  `],
})
export class DashboardComponent implements OnInit {
  readonly dashboardStore = inject(DashboardStore);
  readonly appointmentStore = inject(AppointmentStore);
  readonly authStore = inject(AuthStore);
  readonly notificationStore = inject(NotificationStore);
  private readonly router = inject(Router);

  ngOnInit(): void {
    this.dashboardStore.loadDashboard();
    this.appointmentStore.loadAppointments();

    const userId = this.authStore.user()?.userId;
    if (userId) {
      this.notificationStore.loadNotifications(userId);
    }
  }

  navigateTo(route?: string): void {
    if (route) {
      this.router.navigate([route]);
    }
  }

  viewAppointment(apt: AppointmentListDto): void {
    this.router.navigate(['/appointments', apt.appointmentId]);
  }
}
