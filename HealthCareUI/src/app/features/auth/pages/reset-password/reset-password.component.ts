import { Component, ChangeDetectionStrategy, inject, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, ActivatedRoute } from '@angular/router';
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
  selector: 'hc-reset-password',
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
            <h2 class="auth-title">Reset Password</h2>
            <p class="auth-description">Enter your new password below.</p>

            @if (authStore.error()) {
              <div class="auth-error" role="alert">
                <mat-icon>error_outline</mat-icon>
                <span>{{ authStore.error() }}</span>
              </div>
            }

            <form [formGroup]="resetForm" (ngSubmit)="onSubmit()" novalidate>
              <mat-form-field class="full-width">
                <mat-label>New Password</mat-label>
                <input matInput [type]="hidePassword() ? 'password' : 'text'"
                       formControlName="newPassword" placeholder="Enter new password"
                       autocomplete="new-password">
                <mat-icon matPrefix>lock</mat-icon>
                <button mat-icon-button matSuffix type="button"
                        (click)="hidePassword.set(!hidePassword())"
                        [attr.aria-label]="hidePassword() ? 'Show password' : 'Hide password'">
                  <mat-icon>{{ hidePassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
                </button>
                @if (resetForm.get('newPassword')?.hasError('required') && resetForm.get('newPassword')?.touched) {
                  <mat-error>Password is required</mat-error>
                }
                @if (resetForm.get('newPassword')?.hasError('weakPassword') && resetForm.get('newPassword')?.touched) {
                  <mat-error>Password must contain uppercase, lowercase, number, and special character</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Confirm New Password</mat-label>
                <input matInput [type]="hideConfirmPassword() ? 'password' : 'text'"
                       formControlName="confirmPassword" placeholder="Re-enter new password"
                       autocomplete="new-password">
                <mat-icon matPrefix>lock_outline</mat-icon>
                <button mat-icon-button matSuffix type="button"
                        (click)="hideConfirmPassword.set(!hideConfirmPassword())"
                        [attr.aria-label]="hideConfirmPassword() ? 'Show' : 'Hide'">
                  <mat-icon>{{ hideConfirmPassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
                </button>
                @if (resetForm.get('confirmPassword')?.hasError('passwordMismatch') && resetForm.get('confirmPassword')?.touched) {
                  <mat-error>Passwords do not match</mat-error>
                }
              </mat-form-field>

              <button mat-flat-button color="primary" type="submit"
                      class="auth-submit full-width"
                      [disabled]="resetForm.invalid || authStore.isLoading()">
                @if (authStore.isLoading()) {
                  <mat-spinner diameter="20" />
                  <span>Resetting...</span>
                } @else {
                  <span>Reset Password</span>
                }
              </button>
            </form>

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
      min-height: 100vh; display: flex;
      align-items: center; justify-content: center;
      background: linear-gradient(135deg, #1976d2 0%, #004ba0 100%);
      padding: 24px;
    }
    .auth-container { width: 100%; max-width: 440px; }
    .auth-branding { text-align: center; margin-bottom: 32px; }
    .brand-icon { font-size: 48px; width: 48px; height: 48px; color: white; }
    .brand-title { font-size: 28px; font-weight: 700; color: white; margin: 12px 0 0; }
    .auth-card {
      border-radius: 16px; padding: 32px;
      box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    }
    .auth-title { font-size: 22px; font-weight: 600; margin: 0 0 4px; }
    .auth-description { font-size: 14px; color: var(--text-secondary); margin: 0 0 24px; }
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
export class ResetPasswordComponent implements OnInit {
  readonly authStore = inject(AuthStore);
  private readonly fb = inject(FormBuilder);
  private readonly route = inject(ActivatedRoute);

  readonly hidePassword = signal(true);
  readonly hideConfirmPassword = signal(true);

  resetForm!: FormGroup;
  private token = '';
  private email = '';

  ngOnInit(): void {
    this.authStore.clearError();
    this.token = this.route.snapshot.queryParamMap.get('token') || '';
    this.email = this.route.snapshot.queryParamMap.get('email') || '';

    this.resetForm = this.fb.group(
      {
        newPassword: ['', [Validators.required, Validators.minLength(8), CustomValidators.strongPassword]],
        confirmPassword: ['', [Validators.required]],
      },
      { validators: CustomValidators.passwordMatch('newPassword', 'confirmPassword') },
    );
  }

  onSubmit(): void {
    if (this.resetForm.invalid) {
      this.resetForm.markAllAsTouched();
      return;
    }

    const { newPassword } = this.resetForm.value;
    this.authStore.resetPassword({
      email: this.email,
      token: this.token,
      newPassword,
    });
  }
}
