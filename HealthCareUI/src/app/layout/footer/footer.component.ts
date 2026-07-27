import { Component, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { environment } from '@env';

@Component({
  selector: 'hc-footer',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <footer class="app-footer" role="contentinfo">
      <div class="footer-content">
        <span class="footer-copyright">
          &copy; {{ currentYear }} HealthCare EMR. All rights reserved.
        </span>
        <span class="footer-version">
          v{{ version }}
        </span>
      </div>
    </footer>
  `,
  styles: [`
    .app-footer {
      padding: 12px 24px;
      border-top: 1px solid var(--border-color);
      background: var(--bg-secondary);
    }

    .footer-content {
      display: flex;
      align-items: center;
      justify-content: space-between;
      max-width: 1400px;
      margin: 0 auto;
    }

    .footer-copyright {
      font-size: 12px;
      color: var(--text-secondary);
    }

    .footer-version {
      font-size: 11px;
      color: var(--text-disabled);
      font-family: monospace;
    }

    @media (max-width: 576px) {
      .footer-content {
        flex-direction: column;
        gap: 4px;
        text-align: center;
      }
    }
  `],
})
export class FooterComponent {
  readonly currentYear = new Date().getFullYear();
  readonly version = environment.appVersion;
}
