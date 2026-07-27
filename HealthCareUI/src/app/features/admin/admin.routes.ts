import { Routes } from '@angular/router';
import { roleGuard } from '@guards/role.guard';
import { UserRole } from '@enums/app.enums';

export const ADMIN_ROUTES: Routes = [
  {
    path: '',
    canActivate: [roleGuard],
    data: { roles: [UserRole.Admin] },
    loadComponent: () =>
      import('./pages/admin-dashboard/admin-dashboard.component').then(
        (m) => m.AdminDashboardComponent,
      ),
  },
];
