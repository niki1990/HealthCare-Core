import { Component, ChangeDetectionStrategy, input, output, OnInit, OnDestroy, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatIconModule } from '@angular/material/icon';
import { MatButtonModule } from '@angular/material/button';
import { Subject, debounceTime, distinctUntilChanged, takeUntil } from 'rxjs';
import { APP_CONSTANTS } from '@constants/app.constants';

@Component({
  selector: 'hc-search-box',
  standalone: true,
  imports: [CommonModule, FormsModule, MatFormFieldModule, MatInputModule, MatIconModule, MatButtonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <mat-form-field class="search-field" [class.compact]="compact()">
      <mat-icon matPrefix>search</mat-icon>
      <input
        matInput
        type="text"
        [placeholder]="placeholder()"
        [value]="searchValue()"
        (input)="onInput($event)"
        [attr.aria-label]="placeholder()"
      />
      @if (searchValue()) {
        <button
          matSuffix
          mat-icon-button
          (click)="clear()"
          aria-label="Clear search">
          <mat-icon>close</mat-icon>
        </button>
      }
    </mat-form-field>
  `,
  styles: [`
    .search-field {
      width: 100%;
      max-width: 400px;

      &.compact {
        max-width: 280px;
      }
    }

    :host ::ng-deep .mat-mdc-form-field-subscript-wrapper {
      display: none;
    }
  `],
})
export class SearchBoxComponent implements OnInit, OnDestroy {
  readonly placeholder = input<string>('Search...');
  readonly debounce = input<number>(APP_CONSTANTS.DEBOUNCE_TIME);
  readonly compact = input<boolean>(false);
  readonly initialValue = input<string>('');
  readonly searchChange = output<string>();

  readonly searchValue = signal<string>('');

  private readonly searchSubject = new Subject<string>();
  private readonly destroy$ = new Subject<void>();

  ngOnInit(): void {
    this.searchValue.set(this.initialValue());
    this.searchSubject.pipe(
      debounceTime(this.debounce()),
      distinctUntilChanged(),
      takeUntil(this.destroy$),
    ).subscribe((value) => {
      this.searchChange.emit(value);
    });
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  onInput(event: Event): void {
    const value = (event.target as HTMLInputElement).value;
    this.searchValue.set(value);
    this.searchSubject.next(value);
  }

  clear(): void {
    this.searchValue.set('');
    this.searchSubject.next('');
  }
}
