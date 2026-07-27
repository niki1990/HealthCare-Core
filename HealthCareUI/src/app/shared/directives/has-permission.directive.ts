import { Directive, input, TemplateRef, ViewContainerRef, inject, effect } from '@angular/core';
import { AuthService } from '@services/auth.service';

@Directive({
  selector: '[hcHasPermission]',
  standalone: true,
})
export class HasPermissionDirective {
  readonly hcHasPermission = input.required<string | string[]>();

  private readonly authService = inject(AuthService);
  private readonly templateRef = inject(TemplateRef<unknown>);
  private readonly viewContainer = inject(ViewContainerRef);
  private isVisible = false;

  constructor() {
    effect(() => {
      const permissions = this.hcHasPermission();
      const permissionsArray = Array.isArray(permissions) ? permissions : [permissions];
      const hasPermission = this.authService.hasAnyPermission(permissionsArray);

      if (hasPermission && !this.isVisible) {
        this.viewContainer.createEmbeddedView(this.templateRef);
        this.isVisible = true;
      } else if (!hasPermission && this.isVisible) {
        this.viewContainer.clear();
        this.isVisible = false;
      }
    });
  }
}
