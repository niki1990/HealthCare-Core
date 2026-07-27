import { Injectable } from '@angular/core';
import { environment } from '@env';
import { LogLevel } from '@enums/app.enums';

interface LogEntry {
  timestamp: string;
  level: LogLevel;
  source: string;
  message: string;
  data?: unknown;
}

@Injectable({ providedIn: 'root' })
export class LoggerService {
  private readonly logBuffer: LogEntry[] = [];
  private readonly maxBufferSize = 500;
  private readonly enableConsole = environment.logging.enableConsole;
  private readonly minLevel = this.getLogLevelPriority(environment.logging.level as LogLevel);

  debug(source: string, message: string, data?: unknown): void {
    this.log(LogLevel.Debug, source, message, data);
  }

  info(source: string, message: string, data?: unknown): void {
    this.log(LogLevel.Info, source, message, data);
  }

  warn(source: string, message: string, data?: unknown): void {
    this.log(LogLevel.Warn, source, message, data);
  }

  error(source: string, message: string, data?: unknown): void {
    this.log(LogLevel.Error, source, message, data);
  }

  getLogBuffer(): ReadonlyArray<LogEntry> {
    return [...this.logBuffer];
  }

  clearBuffer(): void {
    this.logBuffer.length = 0;
  }

  private log(level: LogLevel, source: string, message: string, data?: unknown): void {
    const levelPriority = this.getLogLevelPriority(level);

    if (levelPriority < this.minLevel) {
      return;
    }

    const entry: LogEntry = {
      timestamp: new Date().toISOString(),
      level,
      source,
      message,
      data,
    };

    this.addToBuffer(entry);

    if (this.enableConsole) {
      this.writeToConsole(entry);
    }
  }

  private addToBuffer(entry: LogEntry): void {
    this.logBuffer.push(entry);
    if (this.logBuffer.length > this.maxBufferSize) {
      this.logBuffer.shift();
    }
  }

  private writeToConsole(entry: LogEntry): void {
    const prefix = `[${entry.timestamp}] [${entry.level.toUpperCase()}] [${entry.source}]`;
    const args: unknown[] = [prefix, entry.message];

    if (entry.data !== undefined) {
      args.push(entry.data);
    }

    switch (entry.level) {
      case LogLevel.Debug:
        // eslint-disable-next-line no-console
        console.debug(...args);
        break;
      case LogLevel.Info:
        // eslint-disable-next-line no-console
        console.info(...args);
        break;
      case LogLevel.Warn:
        // eslint-disable-next-line no-console
        console.warn(...args);
        break;
      case LogLevel.Error:
        // eslint-disable-next-line no-console
        console.error(...args);
        break;
    }
  }

  private getLogLevelPriority(level: LogLevel): number {
    const priorities: Record<LogLevel, number> = {
      [LogLevel.Debug]: 0,
      [LogLevel.Info]: 1,
      [LogLevel.Warn]: 2,
      [LogLevel.Error]: 3,
    };
    return priorities[level] ?? 0;
  }
}
