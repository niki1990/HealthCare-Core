import { Routes } from '@angular/router';
import { authGuard } from '@guards/auth.guard';
import { noAuthGuard } from '@guards/no-auth.guard';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'dashboard',
    pathMatch: 'full',
  },
  {
    path: 'auth',
    canActivate: [noAuthGuard],
    loadChildren: () => import('@features/auth/auth.routes').then((m) => m.AUTH_ROUTES),
  },
  {
    path: '',
    canActivate: [authGuard],
    loadComponent: () => import('@layout/layout.component').then((m) => m.LayoutComponent),
    children: [
      {
        path: 'dashboard',
        loadChildren: () =>
          import('@features/dashboard/dashboard.routes').then((m) => m.DASHBOARD_ROUTES),
      },
      {
        path: 'patients',
        loadChildren: () =>
          import('@features/patient/patient.routes').then((m) => m.PATIENT_ROUTES),
      },
      {
        path: 'doctors',
        loadChildren: () =>
          import('@features/doctor/doctor.routes').then((m) => m.DOCTOR_ROUTES),
      },
      {
        path: 'appointments',
        loadChildren: () =>
          import('@features/appointment/appointment.routes').then((m) => m.APPOINTMENT_ROUTES),
      },
      {
        path: 'billing',
        loadChildren: () =>
          import('@features/billing/billing.routes').then((m) => m.BILLING_ROUTES),
      },
      {
        path: 'notifications',
        loadChildren: () =>
          import('@features/notification/notification.routes').then((m) => m.NOTIFICATION_ROUTES),
      },
      {
        path: 'reports',
        loadChildren: () =>
          import('@features/reports/reports.routes').then((m) => m.REPORTS_ROUTES),
      },
      {
        path: 'admin',
        loadChildren: () =>
          import('@features/admin/admin.routes').then((m) => m.ADMIN_ROUTES),
      },
    ],
  },
  {
    path: 'error/403',
    loadComponent: () =>
      import('@shared/components/errors/forbidden/forbidden.component').then(
        (m) => m.ForbiddenComponent,
      ),
  },
  {
    path: 'error/500',
    loadComponent: () =>
      import('@shared/components/errors/server-error/server-error.component').then(
        (m) => m.ServerErrorComponent,
      ),
  },
  {
    path: '**',
    loadComponent: () =>
      import('@shared/components/errors/not-found/not-found.component').then(
        (m) => m.NotFoundComponent,
      ),
  },
];
