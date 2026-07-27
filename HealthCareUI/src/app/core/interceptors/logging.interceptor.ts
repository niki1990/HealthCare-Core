import { HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { tap, finalize } from 'rxjs';
import { LoggerService } from '@services/logger.service';

export const loggingInterceptor: HttpInterceptorFn = (req, next) => {
  const logger = inject(LoggerService);
  const startTime = Date.now();

  logger.debug('HttpClient', `${req.method} ${req.url}`, {
    method: req.method,
    url: req.url,
    hasBody: !!req.body,
  });

  return next(req).pipe(
    tap({
      error: (error) => {
        const elapsed = Date.now() - startTime;
        logger.error('HttpClient', `${req.method} ${req.url} failed (${elapsed}ms)`, {
          status: error.status,
          message: error.message,
        });
      },
    }),
    finalize(() => {
      const elapsed = Date.now() - startTime;
      if (elapsed > 5000) {
        logger.warn('HttpClient', `Slow request: ${req.method} ${req.url} (${elapsed}ms)`);
      } else {
        logger.debug('HttpClient', `${req.method} ${req.url} completed (${elapsed}ms)`);
      }
    }),
  );
};
