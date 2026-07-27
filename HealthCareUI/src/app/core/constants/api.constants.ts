export const API_ENDPOINTS = {
  AUTH: {
    LOGIN: '/auth/login',
    REGISTER: '/auth/register',
    REFRESH_TOKEN: '/auth/refresh-token',
    FORGOT_PASSWORD: '/auth/forgot-password',
    RESET_PASSWORD: '/auth/reset-password',
    CHANGE_PASSWORD: '/auth/change-password',
    VERIFY_EMAIL: '/auth/verify-email',
  },
  PATIENTS: {
    BASE: '/patients',
    BY_ID: (id: string) => `/patients/${id}`,
    MEDICAL_HISTORY: (id: string) => `/patients/${id}/medical-history`,
    DOCUMENTS: (id: string) => `/patients/${id}/documents`,
    VITALS: (id: string) => `/patients/${id}/vitals`,
  },
  DOCTORS: {
    BASE: '/doctors',
    BY_ID: (id: string) => `/doctors/${id}`,
    AVAILABILITY: (id: string) => `/doctors/${id}/availability`,
    SCHEDULE: (id: string) => `/doctors/${id}/schedule`,
  },
  APPOINTMENTS: {
    BASE: '/appointments',
    BY_ID: (id: string) => `/appointments/${id}`,
    CANCEL: (id: string) => `/appointments/${id}/cancel`,
    RESCHEDULE: (id: string) => `/appointments/${id}/reschedule`,
    CONFIRM: (id: string) => `/appointments/${id}/confirm`,
  },
  BILLING: {
    BASE: '/billing',
    BY_ID: (id: string) => `/billing/${id}`,
    PAYMENTS: '/billing/payments',
    REFUNDS: '/billing/refunds',
  },
  NOTIFICATIONS: {
    USER: (userId: string) => `/notifications/user/${userId}`,
    ALL: (userId: string) => `/notifications/${userId}/all`,
    SEND: '/notifications',
    MARK_READ: (id: string) => `/notifications/${id}/mark-read`,
  },
  REPORTS: {
    DASHBOARD: '/reports/dashboard',
    APPOINTMENTS: '/reports/appointments',
    REVENUE: '/reports/revenue',
    PATIENTS: '/reports/patients',
  },
} as const;
