export interface ApiResult<T> {
  isSuccess: boolean;
  value?: T;
  errors?: string[];
}

export interface PagedResult<T> {
  items: T[];
  totalCount: number;
  pageNumber: number;
  pageSize: number;
  totalPages: number;
  hasPreviousPage: boolean;
  hasNextPage: boolean;
}

export interface PaginationParams {
  pageNumber: number;
  pageSize: number;
  searchTerm?: string;
  sortColumn?: string;
  sortDirection?: 'asc' | 'desc';
}

export interface SelectOption {
  value: string;
  label: string;
  disabled?: boolean;
}

export interface BreadcrumbItem {
  label: string;
  route?: string;
  icon?: string;
}

export interface TableColumn {
  key: string;
  label: string;
  sortable?: boolean;
  filterable?: boolean;
  type?: 'text' | 'date' | 'number' | 'currency' | 'status' | 'boolean' | 'action';
  width?: string;
  align?: 'left' | 'center' | 'right';
  format?: string;
  cssClass?: string;
  visible?: boolean;
  sticky?: boolean;
}

export interface TableAction {
  key: string;
  label: string;
  icon: string;
  color?: 'primary' | 'accent' | 'warn';
  tooltip?: string;
  visible?: (row: unknown) => boolean;
  disabled?: (row: unknown) => boolean;
}

export interface ConfirmDialogData {
  title: string;
  message: string;
  confirmText?: string;
  cancelText?: string;
  confirmColor?: 'primary' | 'accent' | 'warn';
  icon?: string;
}

export interface DialogResult<T = unknown> {
  confirmed: boolean;
  data?: T;
}

export interface MenuItem {
  label: string;
  icon: string;
  route?: string;
  children?: MenuItem[];
  roles?: string[];
  permissions?: string[];
  badge?: string;
  badgeColor?: string;
  expanded?: boolean;
  divider?: boolean;
}

export interface DashboardCard {
  title: string;
  value: string | number;
  icon: string;
  color: string;
  trend?: number;
  trendLabel?: string;
  route?: string;
}
