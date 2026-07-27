import { Injectable, inject } from '@angular/core';
import { Observable, tap } from 'rxjs';
import { Router } from '@angular/router';
import { ApiService } from './api.service';
import { StorageService } from './storage.service';
import { LoggerService } from './logger.service';
import { API_ENDPOINTS } from '@constants/api.constants';
import { STORAGE_KEYS } from '@constants/app.constants';
import {
  LoginRequest,
  RegisterRequest,
  RefreshTokenRequest,
  ForgotPasswordRequest,
  ResetPasswordRequest,
  ChangePasswordRequest,
  AuthResponse,
  RegisterResponse,
  UserDto,
} from '@models/auth.model';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly api = inject(ApiService);
  private readonly storage = inject(StorageService);
  private readonly logger = inject(LoggerService);
  private readonly router = inject(Router);

  login(request: LoginRequest): Observable<AuthResponse> {
    return this.api.post<AuthResponse>(API_ENDPOINTS.AUTH.LOGIN, request).pipe(
      tap((response) => {
        this.storeAuthData(response);
        this.logger.info('AuthService', 'User logged in successfully', {
          userId: response.user.userId,
        });
      }),
    );
  }

  register(request: RegisterRequest): Observable<RegisterResponse> {
    return this.api.post<RegisterResponse>(API_ENDPOINTS.AUTH.REGISTER, request).pipe(
      tap((response) => {
        this.logger.info('AuthService', 'User registered successfully', {
          userId: response.userId,
        });
      }),
    );
  }

  refreshToken(): Observable<AuthResponse> {
    const refreshToken = this.getRefreshToken();

    if (!refreshToken) {
      throw new Error('No refresh token available');
    }

    const request: RefreshTokenRequest = { refreshToken };

    return this.api.post<AuthResponse>(API_ENDPOINTS.AUTH.REFRESH_TOKEN, request).pipe(
      tap((response) => {
        this.storeAuthData(response);
        this.logger.debug('AuthService', 'Token refreshed successfully');
      }),
    );
  }

  forgotPassword(request: ForgotPasswordRequest): Observable<{ message: string }> {
    return this.api.post<{ message: string }>(API_ENDPOINTS.AUTH.FORGOT_PASSWORD, request);
  }

  resetPassword(request: ResetPasswordRequest): Observable<{ message: string }> {
    return this.api.post<{ message: string }>(API_ENDPOINTS.AUTH.RESET_PASSWORD, request);
  }

  changePassword(request: ChangePasswordRequest): Observable<{ message: string }> {
    return this.api.post<{ message: string }>(API_ENDPOINTS.AUTH.CHANGE_PASSWORD, request);
  }

  logout(): void {
    this.clearAuthData();
    this.logger.info('AuthService', 'User logged out');
    this.router.navigate(['/auth/login']);
  }

  getAccessToken(): string | null {
    return this.storage.get<string>(STORAGE_KEYS.ACCESS_TOKEN);
  }

  getRefreshToken(): string | null {
    return this.storage.get<string>(STORAGE_KEYS.REFRESH_TOKEN);
  }

  getCurrentUser(): UserDto | null {
    return this.storage.get<UserDto>(STORAGE_KEYS.USER);
  }

  isAuthenticated(): boolean {
    const token = this.getAccessToken();
    const expiresAt = this.storage.get<string>(STORAGE_KEYS.TOKEN_EXPIRES);

    if (!token || !expiresAt) {
      return false;
    }

    return new Date(expiresAt) > new Date();
  }

  isTokenExpired(): boolean {
    const expiresAt = this.storage.get<string>(STORAGE_KEYS.TOKEN_EXPIRES);
    if (!expiresAt) {
      return true;
    }
    return new Date(expiresAt) <= new Date();
  }

  hasRole(role: string): boolean {
    const user = this.getCurrentUser();
    return user?.roles.includes(role) ?? false;
  }

  hasAnyRole(roles: string[]): boolean {
    const user = this.getCurrentUser();
    return user?.roles.some((r) => roles.includes(r)) ?? false;
  }

  hasPermission(permission: string): boolean {
    const user = this.getCurrentUser();
    return user?.permissions.includes(permission) ?? false;
  }

  hasAnyPermission(permissions: string[]): boolean {
    const user = this.getCurrentUser();
    return user?.permissions.some((p) => permissions.includes(p)) ?? false;
  }

  private storeAuthData(response: AuthResponse): void {
    this.storage.set(STORAGE_KEYS.ACCESS_TOKEN, response.accessToken);
    this.storage.set(STORAGE_KEYS.REFRESH_TOKEN, response.refreshToken);
    this.storage.set(STORAGE_KEYS.TOKEN_EXPIRES, response.expiresAt);
    this.storage.set(STORAGE_KEYS.USER, response.user);
  }

  private clearAuthData(): void {
    this.storage.remove(STORAGE_KEYS.ACCESS_TOKEN);
    this.storage.remove(STORAGE_KEYS.REFRESH_TOKEN);
    this.storage.remove(STORAGE_KEYS.TOKEN_EXPIRES);
    this.storage.remove(STORAGE_KEYS.USER);
  }
}
