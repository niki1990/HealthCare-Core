import { inject } from '@angular/core';
import { CanActivateFn, Router, ActivatedRouteSnapshot } from '@angular/router';
import { AuthService } from '@services/auth.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';

export const roleGuard: CanActivateFn = (route: ActivatedRouteSnapshot) => {
  const authService = inject(AuthService);
  const router = inject(Router);
  const logger = inject(LoggerService);
  const notification = inject(NotificationService);

  const requiredRoles = route.data['roles'] as string[] | undefined;

  if (!requiredRoles || requiredRoles.length === 0) {
    return true;
  }

  if (authService.hasAnyRole(requiredRoles)) {
    return true;
  }

  logger.warn('RoleGuard', 'Access denied - insufficient role', {
    required: requiredRoles,
    userRoles: authService.getCurrentUser()?.roles,
  });

  notification.error('You do not have permission to access this page.');
  return router.createUrlTree(['/error/403']);
};
