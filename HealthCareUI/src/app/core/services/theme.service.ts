import { Injectable, signal, effect, inject } from '@angular/core';
import { StorageService } from './storage.service';
import { STORAGE_KEYS } from '@constants/app.constants';
import { ThemeMode } from '@enums/app.enums';

@Injectable({ providedIn: 'root' })
export class ThemeService {
  private readonly storage = inject(StorageService);

  readonly currentTheme = signal<ThemeMode>(this.loadTheme());
  readonly isDarkMode = signal<boolean>(this.currentTheme() === ThemeMode.Dark);

  constructor() {
    effect(() => {
      const theme = this.currentTheme();
      this.applyTheme(theme);
      this.storage.set(STORAGE_KEYS.THEME, theme);
      this.isDarkMode.set(theme === ThemeMode.Dark);
    });
  }

  toggleTheme(): void {
    const newTheme = this.currentTheme() === ThemeMode.Light ? ThemeMode.Dark : ThemeMode.Light;
    this.currentTheme.set(newTheme);
  }

  setTheme(theme: ThemeMode): void {
    this.currentTheme.set(theme);
  }

  private loadTheme(): ThemeMode {
    const stored = this.storage.get<string>(STORAGE_KEYS.THEME);
    if (stored === ThemeMode.Dark || stored === ThemeMode.Light) {
      return stored;
    }

    if (typeof window !== 'undefined' && window.matchMedia('(prefers-color-scheme: dark)').matches) {
      return ThemeMode.Dark;
    }

    return ThemeMode.Light;
  }

  private applyTheme(theme: ThemeMode): void {
    if (typeof document !== 'undefined') {
      const body = document.body;
      if (theme === ThemeMode.Dark) {
        body.classList.add('dark-theme');
        body.classList.remove('light-theme');
      } else {
        body.classList.add('light-theme');
        body.classList.remove('dark-theme');
      }
    }
  }
}
