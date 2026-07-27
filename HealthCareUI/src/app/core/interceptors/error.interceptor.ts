import { HttpInterceptorFn, HttpErrorResponse } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';

export const errorInterceptor: HttpInterceptorFn = (req, next) => {
  const router = inject(Router);
  const logger = inject(LoggerService);
  const notification = inject(NotificationService);

  return next(req).pipe(
    catchError((error: HttpErrorResponse) => {
      let errorMessage = 'An unexpected error occurred';

      switch (error.status) {
        case 0:
          errorMessage = 'Unable to connect to the server. Please check your network connection.';
          logger.error('ErrorInterceptor', 'Network error', { url: req.url });
          notification.error(errorMessage);
          break;

        case 400:
          errorMessage = extractErrorMessage(error) || 'Bad request. Please check your input.';
          logger.warn('ErrorInterceptor', 'Bad request', { url: req.url, errors: error.error });
          break;

        case 401:
          logger.warn('ErrorInterceptor', 'Unauthorized', { url: req.url });
          break;

        case 403:
          errorMessage = 'You do not have permission to perform this action.';
          logger.warn('ErrorInterceptor', 'Forbidden', { url: req.url });
          notification.error(errorMessage);
          router.navigate(['/error/403']);
          break;

        case 404:
          errorMessage = 'The requested resource was not found.';
          logger.warn('ErrorInterceptor', 'Not found', { url: req.url });
          break;

        case 408:
          errorMessage = 'The request timed out. Please try again.';
          logger.warn('ErrorInterceptor', 'Request timeout', { url: req.url });
          notification.warning(errorMessage);
          break;

        case 429:
          errorMessage = 'Too many requests. Please wait before trying again.';
          logger.warn('ErrorInterceptor', 'Rate limited', { url: req.url });
          notification.warning(errorMessage);
          break;

        case 500:
          errorMessage = 'A server error occurred. Please try again later.';
          logger.error('ErrorInterceptor', 'Server error', { url: req.url, error: error.error });
          notification.error(errorMessage);
          break;

        case 502:
        case 503:
        case 504:
          errorMessage = 'The service is temporarily unavailable. Please try again later.';
          logger.error('ErrorInterceptor', `Service unavailable (${error.status})`, { url: req.url });
          notification.error(errorMessage);
          break;

        default:
          logger.error('ErrorInterceptor', `HTTP error ${error.status}`, {
            url: req.url,
            error: error.error,
          });
          notification.error(errorMessage);
          break;
      }

      return throwError(() => ({
        status: error.status,
        message: errorMessage,
        errors: error.error?.errors || [],
        originalError: error,
      }));
    }),
  );
};

function extractErrorMessage(error: HttpErrorResponse): string {
  if (error.error?.errors && Array.isArray(error.error.errors)) {
    return error.error.errors.join('. ');
  }
  if (error.error?.message) {
    return error.error.message;
  }
  if (typeof error.error === 'string') {
    return error.error;
  }
  return '';
}
