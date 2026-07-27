import { Component, ChangeDetectionStrategy, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterOutlet } from '@angular/router';
import { HeaderComponent } from './header/header.component';
import { SidebarComponent } from './sidebar/sidebar.component';
import { FooterComponent } from './footer/footer.component';
import { StorageService } from '@services/storage.service';
import { STORAGE_KEYS } from '@constants/app.constants';

@Component({
  selector: 'hc-layout',
  standalone: true,
  imports: [CommonModule, RouterOutlet, HeaderComponent, SidebarComponent, FooterComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="app-layout" [class.sidebar-collapsed]="sidebarCollapsed()">
      <hc-sidebar
        [collapsed]="sidebarCollapsed()"
        (collapsedChange)="onSidebarToggle($event)" />
      <div class="main-wrapper">
        <hc-header
          [sidebarCollapsed]="sidebarCollapsed()"
          (toggleSidebar)="onSidebarToggle(!sidebarCollapsed())" />
        <main class="main-content" role="main">
          <router-outlet />
        </main>
        <hc-footer />
      </div>
    </div>
  `,
  styles: [`
    .app-layout {
      display: flex;
      min-height: 100vh;
      background: var(--bg-primary);
    }

    .main-wrapper {
      flex: 1;
      display: flex;
      flex-direction: column;
      margin-left: 260px;
      transition: margin-left 0.3s cubic-bezier(0.4, 0, 0.2, 1);
      min-width: 0;
    }

    .sidebar-collapsed .main-wrapper {
      margin-left: 64px;
    }

    .main-content {
      flex: 1;
      padding: 24px;
      margin-top: 64px;
      overflow-y: auto;
    }

    @media (max-width: 991px) {
      .main-wrapper {
        margin-left: 0;
      }

      .main-content {
        padding: 16px;
      }
    }
  `],
})
export class LayoutComponent {
  private readonly storage = inject(StorageService);

  readonly sidebarCollapsed = signal<boolean>(
    this.storage.get<boolean>(STORAGE_KEYS.SIDEBAR_COLLAPSED) ?? false,
  );

  onSidebarToggle(collapsed: boolean): void {
    this.sidebarCollapsed.set(collapsed);
    this.storage.set(STORAGE_KEYS.SIDEBAR_COLLAPSED, collapsed);
  }
}
