import { inject } from '@angular/core';
import { CanActivateFn, Router, ActivatedRouteSnapshot } from '@angular/router';
import { AuthService } from '@services/auth.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';

export const permissionGuard: CanActivateFn = (route: ActivatedRouteSnapshot) => {
  const authService = inject(AuthService);
  const router = inject(Router);
  const logger = inject(LoggerService);
  const notification = inject(NotificationService);

  const requiredPermissions = route.data['permissions'] as string[] | undefined;

  if (!requiredPermissions || requiredPermissions.length === 0) {
    return true;
  }

  if (authService.hasAnyPermission(requiredPermissions)) {
    return true;
  }

  logger.warn('PermissionGuard', 'Access denied - insufficient permissions', {
    required: requiredPermissions,
    userPermissions: authService.getCurrentUser()?.permissions,
  });

  notification.error('You do not have permission to access this page.');
  return router.createUrlTree(['/error/403']);
};
