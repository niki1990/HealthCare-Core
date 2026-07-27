import { Component, ChangeDetectionStrategy, inject, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { AuthStore } from '@stores/auth.store';
import { CustomValidators } from '@utils/validators.util';

@Component({
  selector: 'hc-login',
  standalone: true,
  imports: [
    CommonModule, RouterLink, ReactiveFormsModule,
    MatCardModule, MatFormFieldModule, MatInputModule,
    MatButtonModule, MatIconModule, MatCheckboxModule,
    MatProgressSpinnerModule,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="auth-page">
      <div class="auth-container">
        <div class="auth-branding">
          <mat-icon class="brand-icon">local_hospital</mat-icon>
          <h1 class="brand-title">HealthCare EMR</h1>
          <p class="brand-subtitle">Enterprise Medical Records Platform</p>
        </div>

        <mat-card class="auth-card">
          <mat-card-content>
            <h2 class="auth-title">Sign In</h2>
            <p class="auth-description">Welcome back. Enter your credentials to access your account.</p>

            @if (authStore.error()) {
              <div class="auth-error" role="alert">
                <mat-icon>error_outline</mat-icon>
                <span>{{ authStore.error() }}</span>
              </div>
            }

            <form [formGroup]="loginForm" (ngSubmit)="onSubmit()" novalidate>
              <mat-form-field class="full-width">
                <mat-label>Email Address</mat-label>
                <input matInput
                       type="email"
                       formControlName="email"
                       placeholder="Enter your email"
                       autocomplete="email"
                       [attr.aria-invalid]="loginForm.get('email')?.invalid && loginForm.get('email')?.touched">
                <mat-icon matPrefix>email</mat-icon>
                @if (loginForm.get('email')?.hasError('required') && loginForm.get('email')?.touched) {
                  <mat-error>Email is required</mat-error>
                }
                @if (loginForm.get('email')?.hasError('email') && loginForm.get('email')?.touched) {
                  <mat-error>Please enter a valid email address</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Password</mat-label>
                <input matInput
                       [type]="hidePassword() ? 'password' : 'text'"
                       formControlName="password"
                       placeholder="Enter your password"
                       autocomplete="current-password"
                       [attr.aria-invalid]="loginForm.get('password')?.invalid && loginForm.get('password')?.touched">
                <mat-icon matPrefix>lock</mat-icon>
                <button mat-icon-button matSuffix type="button"
                        (click)="hidePassword.set(!hidePassword())"
                        [attr.aria-label]="hidePassword() ? 'Show password' : 'Hide password'">
                  <mat-icon>{{ hidePassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
                </button>
                @if (loginForm.get('password')?.hasError('required') && loginForm.get('password')?.touched) {
                  <mat-error>Password is required</mat-error>
                }
              </mat-form-field>

              <div class="auth-options">
                <mat-checkbox formControlName="rememberMe" color="primary">
                  Remember me
                </mat-checkbox>
                <a routerLink="/auth/forgot-password" class="forgot-link">
                  Forgot password?
                </a>
              </div>

              <button mat-flat-button
                      color="primary"
                      type="submit"
                      class="auth-submit full-width"
                      [disabled]="loginForm.invalid || authStore.isLoading()">
                @if (authStore.isLoading()) {
                  <mat-spinner diameter="20" />
                  <span>Signing in...</span>
                } @else {
                  <span>Sign In</span>
                }
              </button>
            </form>

            <div class="auth-footer">
              <span>Don't have an account?</span>
              <a routerLink="/auth/register">Create Account</a>
            </div>
          </mat-card-content>
        </mat-card>
      </div>
    </div>
  `,
  styles: [`
    .auth-page {
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      background: linear-gradient(135deg, #1976d2 0%, #004ba0 100%);
      padding: 24px;
    }

    .auth-container {
      width: 100%;
      max-width: 440px;
    }

    .auth-branding {
      text-align: center;
      margin-bottom: 32px;
    }

    .brand-icon {
      font-size: 48px;
      width: 48px;
      height: 48px;
      color: white;
    }

    .brand-title {
      font-size: 28px;
      font-weight: 700;
      color: white;
      margin: 12px 0 4px;
    }

    .brand-subtitle {
      font-size: 14px;
      color: rgba(255, 255, 255, 0.8);
      margin: 0;
    }

    .auth-card {
      border-radius: 16px;
      padding: 32px;
      box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    }

    .auth-title {
      font-size: 22px;
      font-weight: 600;
      margin: 0 0 4px;
      color: var(--text-primary);
    }

    .auth-description {
      font-size: 14px;
      color: var(--text-secondary);
      margin: 0 0 24px;
    }

    .auth-error {
      display: flex;
      align-items: center;
      gap: 8px;
      padding: 12px 16px;
      background: #ffebee;
      border-radius: 8px;
      margin-bottom: 16px;
      font-size: 13px;
      color: #c62828;

      mat-icon { font-size: 20px; width: 20px; height: 20px; }
    }

    .full-width { width: 100%; }

    .auth-options {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 24px;
    }

    .forgot-link {
      font-size: 13px;
      color: var(--color-primary);
      text-decoration: none;
      font-weight: 500;

      &:hover { text-decoration: underline; }
    }

    .auth-submit {
      height: 48px;
      font-size: 16px;
      font-weight: 500;
      border-radius: 8px;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 8px;
    }

    .auth-footer {
      text-align: center;
      margin-top: 24px;
      font-size: 14px;
      color: var(--text-secondary);

      a {
        color: var(--color-primary);
        font-weight: 500;
        margin-left: 4px;
        text-decoration: none;

        &:hover { text-decoration: underline; }
      }
    }
  `],
})
export class LoginComponent implements OnInit {
  readonly authStore = inject(AuthStore);
  private readonly fb = inject(FormBuilder);

  readonly hidePassword = signal(true);

  loginForm!: FormGroup;

  ngOnInit(): void {
    this.authStore.clearError();
    this.loginForm = this.fb.group({
      email: ['', [Validators.required, CustomValidators.email]],
      password: ['', [Validators.required]],
      rememberMe: [false],
    });
  }

  onSubmit(): void {
    if (this.loginForm.invalid) {
      this.loginForm.markAllAsTouched();
      return;
    }

    const { email, password } = this.loginForm.value;
    this.authStore.login({ email, password });
  }
}
