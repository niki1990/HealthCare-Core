import { Routes } from '@angular/router';

export const APPOINTMENT_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/appointment-list/appointment-list.component').then(
        (m) => m.AppointmentListComponent,
      ),
  },
  {
    path: 'book',
    loadComponent: () =>
      import('./pages/book-appointment/book-appointment.component').then(
        (m) => m.BookAppointmentComponent,
      ),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/appointment-detail/appointment-detail.component').then(
        (m) => m.AppointmentDetailComponent,
      ),
  },
];
