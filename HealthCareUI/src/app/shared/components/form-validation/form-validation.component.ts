import { Component, ChangeDetectionStrategy, input, computed } from '@angular/core';
import { CommonModule } from '@angular/common';
import { AbstractControl, ValidationErrors } from '@angular/forms';
import { VALIDATION_MESSAGES } from '@constants/app.constants';

@Component({
  selector: 'hc-form-validation',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @if (shouldShow()) {
      <div class="validation-error" role="alert" aria-live="polite">
        {{ errorMessage() }}
      </div>
    }
  `,
  styles: [`
    .validation-error {
      font-size: 12px;
      color: #f44336;
      margin-top: 4px;
      line-height: 1.3;
    }
  `],
})
export class FormValidationComponent {
  readonly control = input.required<AbstractControl>();
  readonly customMessages = input<Record<string, string>>({});

  readonly shouldShow = computed(() => {
    const ctrl = this.control();
    return ctrl && ctrl.invalid && (ctrl.dirty || ctrl.touched);
  });

  readonly errorMessage = computed(() => {
    const ctrl = this.control();
    if (!ctrl || !ctrl.errors) return '';
    return this.getErrorMessage(ctrl.errors);
  });

  private getErrorMessage(errors: ValidationErrors): string {
    const customs = this.customMessages();

    for (const key of Object.keys(errors)) {
      if (customs[key]) return customs[key];
      if (VALIDATION_MESSAGES[key]) {
        let message = VALIDATION_MESSAGES[key];
        const error = errors[key];
        if (typeof error === 'object') {
          if (error.requiredLength) message = message.replace('{0}', error.requiredLength);
          if (error.min) message = message.replace('{0}', error.min);
          if (error.max) message = message.replace('{0}', error.max);
        }
        return message;
      }
    }

    return 'Invalid value';
  }
}
