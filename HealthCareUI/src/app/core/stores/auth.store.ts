import { Injectable, inject, signal, computed } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '@services/auth.service';
import { LoggerService } from '@services/logger.service';
import { NotificationService } from '@services/notification.service';
import {
  LoginRequest,
  RegisterRequest,
  ForgotPasswordRequest,
  ResetPasswordRequest,
  UserDto,
  AuthState,
} from '@models/auth.model';

@Injectable({ providedIn: 'root' })
export class AuthStore {
  private readonly authService = inject(AuthService);
  private readonly router = inject(Router);
  private readonly logger = inject(LoggerService);
  private readonly notification = inject(NotificationService);

  private readonly state = signal<AuthState>({
    user: this.authService.getCurrentUser(),
    accessToken: this.authService.getAccessToken(),
    refreshToken: this.authService.getRefreshToken(),
    expiresAt: null,
    isAuthenticated: this.authService.isAuthenticated(),
    isLoading: false,
    error: null,
  });

  readonly user = computed(() => this.state().user);
  readonly isAuthenticated = computed(() => this.state().isAuthenticated);
  readonly isLoading = computed(() => this.state().isLoading);
  readonly error = computed(() => this.state().error);
  readonly userFullName = computed(() => {
    const u = this.state().user;
    return u ? `${u.firstName} ${u.lastName}` : '';
  });
  readonly userRoles = computed(() => this.state().user?.roles ?? []);
  readonly userInitials = computed(() => {
    const u = this.state().user;
    return u ? `${u.firstName.charAt(0)}${u.lastName.charAt(0)}`.toUpperCase() : '';
  });

  login(request: LoginRequest): void {
    this.patchState({ isLoading: true, error: null });

    this.authService.login(request).subscribe({
      next: (response) => {
        this.patchState({
          user: response.user,
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
          expiresAt: response.expiresAt,
          isAuthenticated: true,
          isLoading: false,
          error: null,
        });
        this.notification.success('Welcome back!');
        this.router.navigate(['/dashboard']);
      },
      error: (err) => {
        const errorMessage = err.message || 'Login failed. Please check your credentials.';
        this.patchState({ isLoading: false, error: errorMessage });
        this.notification.error(errorMessage);
        this.logger.error('AuthStore', 'Login failed', err);
      },
    });
  }

  register(request: RegisterRequest): void {
    this.patchState({ isLoading: true, error: null });

    this.authService.register(request).subscribe({
      next: () => {
        this.patchState({ isLoading: false, error: null });
        this.notification.success('Registration successful! Please log in.');
        this.router.navigate(['/auth/login']);
      },
      error: (err) => {
        const errorMessage = err.message || 'Registration failed. Please try again.';
        this.patchState({ isLoading: false, error: errorMessage });
        this.notification.error(errorMessage);
        this.logger.error('AuthStore', 'Registration failed', err);
      },
    });
  }

  forgotPassword(request: ForgotPasswordRequest): void {
    this.patchState({ isLoading: true, error: null });

    this.authService.forgotPassword(request).subscribe({
      next: () => {
        this.patchState({ isLoading: false, error: null });
        this.notification.success('Password reset instructions have been sent to your email.');
      },
      error: (err) => {
        const errorMessage = err.message || 'Failed to send password reset email.';
        this.patchState({ isLoading: false, error: errorMessage });
        this.notification.error(errorMessage);
      },
    });
  }

  resetPassword(request: ResetPasswordRequest): void {
    this.patchState({ isLoading: true, error: null });

    this.authService.resetPassword(request).subscribe({
      next: () => {
        this.patchState({ isLoading: false, error: null });
        this.notification.success('Password has been reset successfully. Please log in.');
        this.router.navigate(['/auth/login']);
      },
      error: (err) => {
        const errorMessage = err.message || 'Failed to reset password.';
        this.patchState({ isLoading: false, error: errorMessage });
        this.notification.error(errorMessage);
      },
    });
  }

  logout(): void {
    this.authService.logout();
    this.patchState({
      user: null,
      accessToken: null,
      refreshToken: null,
      expiresAt: null,
      isAuthenticated: false,
      isLoading: false,
      error: null,
    });
  }

  updateUser(user: UserDto): void {
    this.patchState({ user });
  }

  clearError(): void {
    this.patchState({ error: null });
  }

  private patchState(partial: Partial<AuthState>): void {
    this.state.update((current) => ({ ...current, ...partial }));
  }
}
