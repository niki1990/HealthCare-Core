import { Routes } from '@angular/router';

export const DOCTOR_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/doctor-list/doctor-list.component').then((m) => m.DoctorListComponent),
  },
  {
    path: 'create',
    loadComponent: () =>
      import('./pages/doctor-form/doctor-form.component').then((m) => m.DoctorFormComponent),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/doctor-detail/doctor-detail.component').then((m) => m.DoctorDetailComponent),
  },
];
