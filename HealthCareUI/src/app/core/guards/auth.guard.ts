import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from '@services/auth.service';
import { LoggerService } from '@services/logger.service';

export const authGuard: CanActivateFn = () => {
  const authService = inject(AuthService);
  const router = inject(Router);
  const logger = inject(LoggerService);

  if (authService.isAuthenticated()) {
    return true;
  }

  logger.info('AuthGuard', 'User not authenticated, redirecting to login');
  return router.createUrlTree(['/auth/login']);
};
