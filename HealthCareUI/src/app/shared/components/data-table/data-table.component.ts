import {
  Component, ChangeDetectionStrategy, input, output, computed,
  OnInit, OnChanges, SimpleChanges, ViewChild,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatTableModule, MatTableDataSource } from '@angular/material/table';
import { MatSortModule, MatSort, Sort } from '@angular/material/sort';
import { MatPaginatorModule, MatPaginator, PageEvent } from '@angular/material/paginator';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { MatTooltipModule } from '@angular/material/tooltip';
import { SelectionModel } from '@angular/cdk/collections';
import { LoadingSpinnerComponent } from '../loading-spinner/loading-spinner.component';
import { EmptyStateComponent } from '../empty-state/empty-state.component';
import { TableColumn, TableAction } from '@models/common.model';
import { APP_CONSTANTS } from '@constants/app.constants';

@Component({
  selector: 'hc-data-table',
  standalone: true,
  imports: [
    CommonModule, MatTableModule, MatSortModule, MatPaginatorModule,
    MatCheckboxModule, MatButtonModule, MatIconModule, MatMenuModule,
    MatTooltipModule, LoadingSpinnerComponent, EmptyStateComponent,
  ],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="data-table-container" [class.loading]="isLoading()">
      @if (isLoading()) {
        <hc-loading-spinner [overlay]="true" message="Loading data..." />
      }

      @if (!isLoading() && dataSource.data.length === 0) {
        <hc-empty-state
          [title]="emptyTitle()"
          [message]="emptyMessage()"
          [icon]="emptyIcon()" />
      } @else {
        <div class="table-wrapper">
          <table
            mat-table
            [dataSource]="dataSource"
            matSort
            (matSortChange)="onSortChange($event)"
            class="mat-elevation-z0">

            @if (selectable()) {
              <ng-container matColumnDef="select">
                <th mat-header-cell *matHeaderCellDef>
                  <mat-checkbox
                    (change)="toggleAllRows()"
                    [checked]="selection.hasValue() && isAllSelected()"
                    [indeterminate]="selection.hasValue() && !isAllSelected()"
                    aria-label="Select all" />
                </th>
                <td mat-cell *matCellDef="let row">
                  <mat-checkbox
                    (click)="$event.stopPropagation()"
                    (change)="toggleRow(row)"
                    [checked]="selection.isSelected(row)"
                    aria-label="Select row" />
                </td>
              </ng-container>
            }

            @for (col of columns(); track col.key) {
              <ng-container [matColumnDef]="col.key">
                <th mat-header-cell *matHeaderCellDef
                    [mat-sort-header]="col.sortable !== false ? col.key : ''"
                    [disabled]="col.sortable === false"
                    [style.width]="col.width || 'auto'"
                    [style.text-align]="col.align || 'left'">
                  {{ col.label }}
                </th>
                <td mat-cell *matCellDef="let row"
                    [style.text-align]="col.align || 'left'"
                    [class]="col.cssClass || ''">
                  {{ getCellValue(row, col) }}
                </td>
              </ng-container>
            }

            @if (actions().length > 0) {
              <ng-container matColumnDef="actions">
                <th mat-header-cell *matHeaderCellDef style="width: 80px; text-align: center">
                  Actions
                </th>
                <td mat-cell *matCellDef="let row" style="text-align: center">
                  <button mat-icon-button [matMenuTriggerFor]="actionMenu"
                          aria-label="Row actions">
                    <mat-icon>more_vert</mat-icon>
                  </button>
                  <mat-menu #actionMenu="matMenu">
                    @for (action of getVisibleActions(row); track action.key) {
                      <button mat-menu-item
                              (click)="onAction(action.key, row)"
                              [disabled]="isActionDisabled(action, row)">
                        <mat-icon [color]="action.color || 'primary'">{{ action.icon }}</mat-icon>
                        <span>{{ action.label }}</span>
                      </button>
                    }
                  </mat-menu>
                </td>
              </ng-container>
            }

            <tr mat-header-row *matHeaderRowDef="displayedColumns()"></tr>
            <tr mat-row *matRowDef="let row; columns: displayedColumns()"
                (click)="onRowClick(row)"
                [class.selected]="selection.isSelected(row)"
                [class.clickable]="rowClickable()"></tr>
          </table>
        </div>

        @if (showPaginator()) {
          <mat-paginator
            [length]="totalCount()"
            [pageSize]="pageSize()"
            [pageSizeOptions]="pageSizeOptions()"
            [pageIndex]="pageIndex()"
            (page)="onPageChange($event)"
            showFirstLastButtons
            aria-label="Select page" />
        }
      }
    </div>
  `,
  styles: [`
    .data-table-container {
      position: relative;
      width: 100%;
      overflow: hidden;
      border-radius: 8px;
      background: var(--bg-card);
    }

    .table-wrapper {
      overflow-x: auto;
    }

    table { width: 100%; }

    tr.clickable { cursor: pointer; }
    tr.selected { background: rgba(25, 118, 210, 0.08); }
    tr.mat-mdc-row:hover { background: var(--bg-hover); }

    th.mat-mdc-header-cell {
      font-weight: 600;
      font-size: 13px;
      color: var(--text-secondary);
    }

    td.mat-mdc-cell {
      font-size: 14px;
      color: var(--text-primary);
    }

    .loading { min-height: 200px; }
  `],
})
export class DataTableComponent<T> implements OnInit, OnChanges {
  readonly columns = input.required<TableColumn[]>();
  readonly data = input.required<T[]>();
  readonly actions = input<TableAction[]>([]);
  readonly isLoading = input<boolean>(false);
  readonly selectable = input<boolean>(false);
  readonly rowClickable = input<boolean>(false);
  readonly showPaginator = input<boolean>(true);
  readonly serverSidePagination = input<boolean>(false);
  readonly totalCount = input<number>(0);
  readonly pageSize = input<number>(APP_CONSTANTS.TABLE.DEFAULT_PAGE_SIZE);
  readonly pageIndex = input<number>(0);
  readonly pageSizeOptions = input<number[]>([...APP_CONSTANTS.TABLE.PAGE_SIZE_OPTIONS]);
  readonly emptyTitle = input<string>('No records found');
  readonly emptyMessage = input<string>('');
  readonly emptyIcon = input<string>('inbox');

  readonly rowClick = output<T>();
  readonly selectionChange = output<T[]>();
  readonly pageChange = output<PageEvent>();
  readonly sortChange = output<Sort>();
  readonly actionClick = output<{ action: string; row: T }>();

  @ViewChild(MatSort) sort!: MatSort;
  @ViewChild(MatPaginator) paginator!: MatPaginator;

  dataSource = new MatTableDataSource<T>([]);
  selection = new SelectionModel<T>(true, []);

  readonly displayedColumns = computed(() => {
    const cols: string[] = [];
    if (this.selectable()) cols.push('select');
    cols.push(...this.columns().filter((c) => c.visible !== false).map((c) => c.key));
    if (this.actions().length > 0) cols.push('actions');
    return cols;
  });

  ngOnInit(): void {
    this.dataSource.data = this.data();
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['data']) {
      this.dataSource.data = this.data();
    }
  }

  getCellValue(row: T, col: TableColumn): string {
    const value = (row as Record<string, unknown>)[col.key];
    if (value === null || value === undefined) return '—';
    if (col.type === 'currency') return `$${Number(value).toFixed(2)}`;
    if (col.type === 'date') return new Date(value as string).toLocaleDateString();
    if (col.type === 'boolean') return value ? 'Yes' : 'No';
    return String(value);
  }

  isAllSelected(): boolean {
    return this.selection.selected.length === this.dataSource.data.length;
  }

  toggleAllRows(): void {
    if (this.isAllSelected()) {
      this.selection.clear();
    } else {
      this.selection.select(...this.dataSource.data);
    }
    this.selectionChange.emit(this.selection.selected);
  }

  toggleRow(row: T): void {
    this.selection.toggle(row);
    this.selectionChange.emit(this.selection.selected);
  }

  onRowClick(row: T): void {
    if (this.rowClickable()) {
      this.rowClick.emit(row);
    }
  }

  onPageChange(event: PageEvent): void {
    this.pageChange.emit(event);
  }

  onSortChange(sort: Sort): void {
    this.sortChange.emit(sort);
  }

  onAction(actionKey: string, row: T): void {
    this.actionClick.emit({ action: actionKey, row });
  }

  getVisibleActions(row: T): TableAction[] {
    return this.actions().filter((a) => !a.visible || a.visible(row));
  }

  isActionDisabled(action: TableAction, row: T): boolean {
    return action.disabled ? action.disabled(row) : false;
  }
}
