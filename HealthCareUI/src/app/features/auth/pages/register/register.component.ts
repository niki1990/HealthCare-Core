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
  selector: 'hc-register',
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
          <p class="brand-subtitle">Create Your Account</p>
        </div>

        <mat-card class="auth-card">
          <mat-card-content>
            <h2 class="auth-title">Register</h2>
            <p class="auth-description">Fill in your details to create a new account.</p>

            @if (authStore.error()) {
              <div class="auth-error" role="alert">
                <mat-icon>error_outline</mat-icon>
                <span>{{ authStore.error() }}</span>
              </div>
            }

            <form [formGroup]="registerForm" (ngSubmit)="onSubmit()" novalidate>
              <div class="form-row">
                <mat-form-field>
                  <mat-label>First Name</mat-label>
                  <input matInput formControlName="firstName" placeholder="First name"
                         autocomplete="given-name">
                  <mat-icon matPrefix>person</mat-icon>
                  @if (registerForm.get('firstName')?.hasError('required') && registerForm.get('firstName')?.touched) {
                    <mat-error>First name is required</mat-error>
                  }
                </mat-form-field>

                <mat-form-field>
                  <mat-label>Last Name</mat-label>
                  <input matInput formControlName="lastName" placeholder="Last name"
                         autocomplete="family-name">
                  @if (registerForm.get('lastName')?.hasError('required') && registerForm.get('lastName')?.touched) {
                    <mat-error>Last name is required</mat-error>
                  }
                </mat-form-field>
              </div>

              <mat-form-field class="full-width">
                <mat-label>Username</mat-label>
                <input matInput formControlName="username" placeholder="Choose a username"
                       autocomplete="username">
                <mat-icon matPrefix>alternate_email</mat-icon>
                @if (registerForm.get('username')?.hasError('required') && registerForm.get('username')?.touched) {
                  <mat-error>Username is required</mat-error>
                }
                @if (registerForm.get('username')?.hasError('minlength') && registerForm.get('username')?.touched) {
                  <mat-error>Username must be at least 3 characters</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Email Address</mat-label>
                <input matInput type="email" formControlName="email" placeholder="Enter your email"
                       autocomplete="email">
                <mat-icon matPrefix>email</mat-icon>
                @if (registerForm.get('email')?.hasError('required') && registerForm.get('email')?.touched) {
                  <mat-error>Email is required</mat-error>
                }
                @if (registerForm.get('email')?.hasError('email') && registerForm.get('email')?.touched) {
                  <mat-error>Please enter a valid email address</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Phone Number (Optional)</mat-label>
                <input matInput type="tel" formControlName="phoneNumber" placeholder="+1 (555) 000-0000"
                       autocomplete="tel">
                <mat-icon matPrefix>phone</mat-icon>
                @if (registerForm.get('phoneNumber')?.hasError('invalidPhone') && registerForm.get('phoneNumber')?.touched) {
                  <mat-error>Please enter a valid phone number</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Password</mat-label>
                <input matInput [type]="hidePassword() ? 'password' : 'text'"
                       formControlName="password" placeholder="Create a strong password"
                       autocomplete="new-password">
                <mat-icon matPrefix>lock</mat-icon>
                <button mat-icon-button matSuffix type="button"
                        (click)="hidePassword.set(!hidePassword())"
                        [attr.aria-label]="hidePassword() ? 'Show password' : 'Hide password'">
                  <mat-icon>{{ hidePassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
                </button>
                @if (registerForm.get('password')?.hasError('required') && registerForm.get('password')?.touched) {
                  <mat-error>Password is required</mat-error>
                }
                @if (registerForm.get('password')?.hasError('weakPassword') && registerForm.get('password')?.touched) {
                  <mat-error>Password must contain uppercase, lowercase, number, and special character</mat-error>
                }
              </mat-form-field>

              <mat-form-field class="full-width">
                <mat-label>Confirm Password</mat-label>
                <input matInput [type]="hideConfirmPassword() ? 'password' : 'text'"
                       formControlName="confirmPassword" placeholder="Re-enter your password"
                       autocomplete="new-password">
                <mat-icon matPrefix>lock_outline</mat-icon>
                <button mat-icon-button matSuffix type="button"
                        (click)="hideConfirmPassword.set(!hideConfirmPassword())"
                        [attr.aria-label]="hideConfirmPassword() ? 'Show password' : 'Hide password'">
                  <mat-icon>{{ hideConfirmPassword() ? 'visibility_off' : 'visibility' }}</mat-icon>
                </button>
                @if (registerForm.get('confirmPassword')?.hasError('passwordMismatch') && registerForm.get('confirmPassword')?.touched) {
                  <mat-error>Passwords do not match</mat-error>
                }
              </mat-form-field>

              <button mat-flat-button color="primary" type="submit"
                      class="auth-submit full-width"
                      [disabled]="registerForm.invalid || authStore.isLoading()">
                @if (authStore.isLoading()) {
                  <mat-spinner diameter="20" />
                  <span>Creating account...</span>
                } @else {
                  <span>Create Account</span>
                }
              </button>
            </form>

            <div class="auth-footer">
              <span>Already have an account?</span>
              <a routerLink="/auth/login">Sign In</a>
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

    .auth-container { width: 100%; max-width: 500px; }

    .auth-branding {
      text-align: center;
      margin-bottom: 32px;
    }

    .brand-icon { font-size: 48px; width: 48px; height: 48px; color: white; }
    .brand-title { font-size: 28px; font-weight: 700; color: white; margin: 12px 0 4px; }
    .brand-subtitle { font-size: 14px; color: rgba(255, 255, 255, 0.8); margin: 0; }

    .auth-card {
      border-radius: 16px;
      padding: 32px;
      box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    }

    .auth-title { font-size: 22px; font-weight: 600; margin: 0 0 4px; }
    .auth-description { font-size: 14px; color: var(--text-secondary); margin: 0 0 24px; }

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

    .form-row {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 16px;
    }

    .auth-submit {
      height: 48px;
      font-size: 16px;
      font-weight: 500;
      border-radius: 8px;
      margin-top: 8px;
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

    @media (max-width: 576px) {
      .form-row { grid-template-columns: 1fr; }
    }
  `],
})
export class RegisterComponent implements OnInit {
  readonly authStore = inject(AuthStore);
  private readonly fb = inject(FormBuilder);

  readonly hidePassword = signal(true);
  readonly hideConfirmPassword = signal(true);

  registerForm!: FormGroup;

  ngOnInit(): void {
    this.authStore.clearError();
    this.registerForm = this.fb.group(
      {
        firstName: ['', [Validators.required, Validators.maxLength(100)]],
        lastName: ['', [Validators.required, Validators.maxLength(100)]],
        username: ['', [Validators.required, Validators.minLength(3), Validators.maxLength(50)]],
        email: ['', [Validators.required, CustomValidators.email]],
        phoneNumber: ['', [CustomValidators.phone]],
        password: ['', [Validators.required, Validators.minLength(8), CustomValidators.strongPassword]],
        confirmPassword: ['', [Validators.required]],
      },
      { validators: CustomValidators.passwordMatch('password', 'confirmPassword') },
    );
  }

  onSubmit(): void {
    if (this.registerForm.invalid) {
      this.registerForm.markAllAsTouched();
      return;
    }

    const { firstName, lastName, username, email, phoneNumber, password } = this.registerForm.value;
    this.authStore.register({
      firstName,
      lastName,
      username,
      email,
      phoneNumber: phoneNumber || undefined,
      password,
    });
  }
}
