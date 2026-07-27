import { Directive, input, TemplateRef, ViewContainerRef, inject, effect } from '@angular/core';
import { AuthService } from '@services/auth.service';

@Directive({
  selector: '[hcHasRole]',
  standalone: true,
})
export class HasRoleDirective {
  readonly hcHasRole = input.required<string | string[]>();

  private readonly authService = inject(AuthService);
  private readonly templateRef = inject(TemplateRef<unknown>);
  private readonly viewContainer = inject(ViewContainerRef);
  private isVisible = false;

  constructor() {
    effect(() => {
      const roles = this.hcHasRole();
      const rolesArray = Array.isArray(roles) ? roles : [roles];
      const hasRole = this.authService.hasAnyRole(rolesArray);

      if (hasRole && !this.isVisible) {
        this.viewContainer.createEmbeddedView(this.templateRef);
        this.isVisible = true;
      } else if (!hasRole && this.isVisible) {
        this.viewContainer.clear();
        this.isVisible = false;
      }
    });
  }
}
