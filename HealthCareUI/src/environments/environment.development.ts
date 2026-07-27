export const environment = {
  production: false,
  apiBaseUrl: '/api',
  appName: 'HealthCare EMR (Dev)',
  appVersion: '1.0.0-dev',
  jwt: {
    tokenKey: 'hc_access_token',
    refreshTokenKey: 'hc_refresh_token',
    tokenExpirationKey: 'hc_token_expires',
  },
  session: {
    timeoutMinutes: 60,
    warningBeforeTimeoutMinutes: 5,
  },
  pagination: {
    defaultPageSize: 20,
    pageSizeOptions: [10, 20, 50, 100],
  },
  logging: {
    level: 'debug',
    enableConsole: true,
    enableRemote: false,
    remoteUrl: '',
  },
  features: {
    enableDarkMode: true,
    enableNotifications: true,
    enableAuditLog: true,
  },
};
