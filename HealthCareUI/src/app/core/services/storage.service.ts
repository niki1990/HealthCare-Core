import { Injectable } from '@angular/core';
import { LoggerService } from './logger.service';

export interface IStorageService {
  get<T>(key: string): T | null;
  set<T>(key: string, value: T): void;
  remove(key: string): void;
  clear(): void;
  has(key: string): boolean;
}

@Injectable({ providedIn: 'root' })
export class StorageService implements IStorageService {
  private readonly prefix = 'hc_';

  constructor(private readonly logger: LoggerService) {}

  get<T>(key: string): T | null {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      const item = localStorage.getItem(prefixedKey);
      if (item === null) {
        return null;
      }
      return JSON.parse(item) as T;
    } catch (error) {
      this.logger.warn('StorageService', `Failed to get item: ${key}`, error);
      return null;
    }
  }

  set<T>(key: string, value: T): void {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      const serialized = JSON.stringify(value);
      localStorage.setItem(prefixedKey, serialized);
    } catch (error) {
      this.logger.error('StorageService', `Failed to set item: ${key}`, error);
    }
  }

  remove(key: string): void {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      localStorage.removeItem(prefixedKey);
    } catch (error) {
      this.logger.warn('StorageService', `Failed to remove item: ${key}`, error);
    }
  }

  clear(): void {
    try {
      const keysToRemove: string[] = [];
      for (let i = 0; i < localStorage.length; i++) {
        const key = localStorage.key(i);
        if (key?.startsWith(this.prefix)) {
          keysToRemove.push(key);
        }
      }
      keysToRemove.forEach((key) => localStorage.removeItem(key));
    } catch (error) {
      this.logger.error('StorageService', 'Failed to clear storage', error);
    }
  }

  has(key: string): boolean {
    const prefixedKey = this.getPrefixedKey(key);
    return localStorage.getItem(prefixedKey) !== null;
  }

  private getPrefixedKey(key: string): string {
    return key.startsWith(this.prefix) ? key : `${this.prefix}${key}`;
  }
}

@Injectable({ providedIn: 'root' })
export class SessionStorageService implements IStorageService {
  private readonly prefix = 'hc_';

  constructor(private readonly logger: LoggerService) {}

  get<T>(key: string): T | null {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      const item = sessionStorage.getItem(prefixedKey);
      if (item === null) {
        return null;
      }
      return JSON.parse(item) as T;
    } catch (error) {
      this.logger.warn('SessionStorageService', `Failed to get item: ${key}`, error);
      return null;
    }
  }

  set<T>(key: string, value: T): void {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      const serialized = JSON.stringify(value);
      sessionStorage.setItem(prefixedKey, serialized);
    } catch (error) {
      this.logger.error('SessionStorageService', `Failed to set item: ${key}`, error);
    }
  }

  remove(key: string): void {
    try {
      const prefixedKey = this.getPrefixedKey(key);
      sessionStorage.removeItem(prefixedKey);
    } catch (error) {
      this.logger.warn('SessionStorageService', `Failed to remove item: ${key}`, error);
    }
  }

  clear(): void {
    try {
      const keysToRemove: string[] = [];
      for (let i = 0; i < sessionStorage.length; i++) {
        const key = sessionStorage.key(i);
        if (key?.startsWith(this.prefix)) {
          keysToRemove.push(key);
        }
      }
      keysToRemove.forEach((key) => sessionStorage.removeItem(key));
    } catch (error) {
      this.logger.error('SessionStorageService', 'Failed to clear session storage', error);
    }
  }

  has(key: string): boolean {
    const prefixedKey = this.getPrefixedKey(key);
    return sessionStorage.getItem(prefixedKey) !== null;
  }

  private getPrefixedKey(key: string): string {
    return key.startsWith(this.prefix) ? key : `${this.prefix}${key}`;
  }
}
