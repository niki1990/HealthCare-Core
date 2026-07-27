export const environment = {
  production: true,
  apiBaseUrl: '/api',
  appName: 'HealthCare EMR',
  appVersion: '1.0.0',
  jwt: {
    tokenKey: 'hc_access_token',
    refreshTokenKey: 'hc_refresh_token',
    tokenExpirationKey: 'hc_token_expires',
  },
  session: {
    timeoutMinutes: 30,
    warningBeforeTimeoutMinutes: 5,
  },
  pagination: {
    defaultPageSize: 20,
    pageSizeOptions: [10, 20, 50, 100],
  },
  logging: {
    level: 'warn',
    enableConsole: false,
    enableRemote: true,
    remoteUrl: '/api/logs',
  },
  features: {
    enableDarkMode: true,
    enableNotifications: true,
    enableAuditLog: true,
  },
};
