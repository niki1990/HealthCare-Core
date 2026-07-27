import { AbstractControl, ValidationErrors, ValidatorFn } from '@angular/forms';
import { APP_CONSTANTS } from '@constants/app.constants';

export class CustomValidators {
  static email(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return emailRegex.test(control.value) ? null : { email: true };
  }

  static phone(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const phoneRegex = /^\+?[\d\s\-()]{10,15}$/;
    return phoneRegex.test(control.value) ? null : { invalidPhone: true };
  }

  static strongPassword(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const value = control.value as string;
    const errors: ValidationErrors = {};

    if (value.length < APP_CONSTANTS.PASSWORD.MIN_LENGTH) {
      errors['minLength'] = true;
    }
    if (APP_CONSTANTS.PASSWORD.REQUIRE_UPPERCASE && !/[A-Z]/.test(value)) {
      errors['noUppercase'] = true;
    }
    if (APP_CONSTANTS.PASSWORD.REQUIRE_LOWERCASE && !/[a-z]/.test(value)) {
      errors['noLowercase'] = true;
    }
    if (APP_CONSTANTS.PASSWORD.REQUIRE_NUMBER && !/\d/.test(value)) {
      errors['noNumber'] = true;
    }
    if (APP_CONSTANTS.PASSWORD.REQUIRE_SPECIAL && !/[!@#$%^&*(),.?":{}|<>]/.test(value)) {
      errors['noSpecial'] = true;
    }

    return Object.keys(errors).length > 0 ? { weakPassword: errors } : null;
  }

  static passwordMatch(passwordField: string, confirmField: string): ValidatorFn {
    return (group: AbstractControl): ValidationErrors | null => {
      const password = group.get(passwordField);
      const confirm = group.get(confirmField);

      if (!password || !confirm) {
        return null;
      }

      if (confirm.errors && !confirm.errors['passwordMismatch']) {
        return null;
      }

      if (password.value !== confirm.value) {
        confirm.setErrors({ passwordMismatch: true });
        return { passwordMismatch: true };
      }

      confirm.setErrors(null);
      return null;
    };
  }

  static noWhitespace(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const isWhitespace = (control.value as string).trim().length === 0;
    return isWhitespace ? { whitespace: true } : null;
  }

  static futureDate(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const inputDate = new Date(control.value);
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    return inputDate > today ? { futureDate: true } : null;
  }

  static pastDate(control: AbstractControl): ValidationErrors | null {
    if (!control.value) {
      return null;
    }
    const inputDate = new Date(control.value);
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    return inputDate < today ? { pastDate: true } : null;
  }

  static age(minAge: number, maxAge: number): ValidatorFn {
    return (control: AbstractControl): ValidationErrors | null => {
      if (!control.value) {
        return null;
      }
      const birthDate = new Date(control.value);
      const today = new Date();
      let age = today.getFullYear() - birthDate.getFullYear();
      const monthDiff = today.getMonth() - birthDate.getMonth();
      if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDate.getDate())) {
        age--;
      }
      if (age < minAge || age > maxAge) {
        return { invalidAge: { min: minAge, max: maxAge, actual: age } };
      }
      return null;
    };
  }

  static minDate(minDate: Date): ValidatorFn {
    return (control: AbstractControl): ValidationErrors | null => {
      if (!control.value) {
        return null;
      }
      const inputDate = new Date(control.value);
      return inputDate < minDate ? { minDate: { min: minDate } } : null;
    };
  }

  static maxDate(maxDate: Date): ValidatorFn {
    return (control: AbstractControl): ValidationErrors | null => {
      if (!control.value) {
        return null;
      }
      const inputDate = new Date(control.value);
      return inputDate > maxDate ? { maxDate: { max: maxDate } } : null;
    };
  }
}
