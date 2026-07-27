import { Component, ChangeDetectionStrategy, inject, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { AuthStore } from '@stores/auth.store';
import { CustomValidators } from '@utils/validators.util';

@Component({
  selector: 'hc-forgot-password',
  standalone: true,
  imports: [
    CommonModule, RouterLink, ReactiveFormsModule,
    MatCardModule, MatFormFieldModule, MatInputModule,
    MatButtonModule, MatIconModule, MatProgressSpinnerModule,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="auth-page">
      <div class="auth-container">
        <div class="auth-branding">
          <mat-icon class="brand-icon">local_hospital</mat-icon>
          <h1 class="brand-title">HealthCare EMR</h1>
        </div>

        <mat-card class="auth-card">
          <mat-card-content>
            @if (!emailSent()) {
              <h2 class="auth-title">Forgot Password</h2>
              <p class="auth-description">
                Enter your email address and we'll send you instructions to reset your password.
              </p>

              @if (authStore.error()) {
                <div class="auth-error" role="alert">
                  <mat-icon>error_outline</mat-icon>
                  <span>{{ authStore.error() }}</span>
                </div>
              }

              <form [formGroup]="forgotForm" (ngSubmit)="onSubmit()" novalidate>
                <mat-form-field class="full-width">
                  <mat-label>Email Address</mat-label>
                  <input matInput type="email" formControlName="email"
                         placeholder="Enter your registered email" autocomplete="email">
                  <mat-icon matPrefix>email</mat-icon>
                  @if (forgotForm.get('email')?.hasError('required') && forgotForm.get('email')?.touched) {
                    <mat-error>Email is required</mat-error>
                  }
                  @if (forgotForm.get('email')?.hasError('email') && forgotForm.get('email')?.touched) {
                    <mat-error>Please enter a valid email address</mat-error>
                  }
                </mat-form-field>

                <button mat-flat-button color="primary" type="submit"
                        class="auth-submit full-width"
                        [disabled]="forgotForm.invalid || authStore.isLoading()">
                  @if (authStore.isLoading()) {
                    <mat-spinner diameter="20" />
                    <span>Sending...</span>
                  } @else {
                    <span>Send Reset Link</span>
                  }
                </button>
              </form>
            } @else {
              <div class="success-state">
                <mat-icon class="success-icon">mark_email_read</mat-icon>
                <h2 class="auth-title">Check Your Email</h2>
                <p class="auth-description">
                  We've sent password reset instructions to your email address.
                  Please check your inbox and follow the link to reset your password.
                </p>
                <button mat-stroked-button color="primary"
                        (click)="emailSent.set(false)" class="full-width">
                  Didn't receive it? Send again
                </button>
              </div>
            }

            <div class="auth-footer">
              <a routerLink="/auth/login">
                <mat-icon>arrow_back</mat-icon>
                Back to Sign In
              </a>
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

    .auth-container { width: 100%; max-width: 440px; }

    .auth-branding { text-align: center; margin-bottom: 32px; }
    .brand-icon { font-size: 48px; width: 48px; height: 48px; color: white; }
    .brand-title { font-size: 28px; font-weight: 700; color: white; margin: 12px 0 0; }

    .auth-card {
      border-radius: 16px;
      padding: 32px;
      box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    }

    .auth-title { font-size: 22px; font-weight: 600; margin: 0 0 4px; }
    .auth-description { font-size: 14px; color: var(--text-secondary); margin: 0 0 24px; line-height: 1.5; }

    .auth-error {
      display: flex; align-items: center; gap: 8px;
      padding: 12px 16px; background: #ffebee;
      border-radius: 8px; margin-bottom: 16px;
      font-size: 13px; color: #c62828;
      mat-icon { font-size: 20px; width: 20px; height: 20px; }
    }

    .full-width { width: 100%; }

    .auth-submit {
      height: 48px; font-size: 16px; font-weight: 500;
      border-radius: 8px; display: flex;
      align-items: center; justify-content: center; gap: 8px;
    }

    .success-state {
      text-align: center;
      .success-icon {
        font-size: 64px; width: 64px; height: 64px;
        color: #4caf50; margin-bottom: 16px;
      }
    }

    .auth-footer {
      text-align: center; margin-top: 24px;
      a {
        display: inline-flex; align-items: center; gap: 4px;
        color: var(--color-primary); font-size: 14px;
        font-weight: 500; text-decoration: none;
        mat-icon { font-size: 18px; width: 18px; height: 18px; }
        &:hover { text-decoration: underline; }
      }
    }
  `],
})
export class ForgotPasswordComponent implements OnInit {
  readonly authStore = inject(AuthStore);
  private readonly fb = inject(FormBuilder);

  readonly emailSent = signal(false);
  forgotForm!: FormGroup;

  ngOnInit(): void {
    this.authStore.clearError();
    this.forgotForm = this.fb.group({
      email: ['', [Validators.required, CustomValidators.email]],
    });
  }

  onSubmit(): void {
    if (this.forgotForm.invalid) {
      this.forgotForm.markAllAsTouched();
      return;
    }

    const { email } = this.forgotForm.value;
    this.authStore.forgotPassword({ email });
    this.emailSent.set(true);
  }
}
