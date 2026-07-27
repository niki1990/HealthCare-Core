import { Injectable } from '@angular/core';
import { HttpClient, HttpParams, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env';
import { PaginationParams } from '@models/common.model';

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly baseUrl = environment.apiBaseUrl;

  constructor(private readonly http: HttpClient) {}

  get<T>(path: string, params?: Record<string, string | number | boolean | undefined>): Observable<T> {
    const httpParams = this.buildParams(params);
    return this.http.get<T>(`${this.baseUrl}${path}`, { params: httpParams });
  }

  getWithPagination<T>(path: string, pagination: PaginationParams): Observable<T> {
    const params: Record<string, string | number | boolean | undefined> = {
      pageNumber: pagination.pageNumber,
      pageSize: pagination.pageSize,
    };

    if (pagination.searchTerm) {
      params['searchTerm'] = pagination.searchTerm;
    }

    if (pagination.sortColumn) {
      params['sortColumn'] = pagination.sortColumn;
    }

    if (pagination.sortDirection) {
      params['sortDirection'] = pagination.sortDirection;
    }

    return this.get<T>(path, params);
  }

  post<T>(path: string, body: unknown): Observable<T> {
    return this.http.post<T>(`${this.baseUrl}${path}`, body);
  }

  put<T>(path: string, body: unknown): Observable<T> {
    return this.http.put<T>(`${this.baseUrl}${path}`, body);
  }

  patch<T>(path: string, body: unknown): Observable<T> {
    return this.http.patch<T>(`${this.baseUrl}${path}`, body);
  }

  delete<T>(path: string): Observable<T> {
    return this.http.delete<T>(`${this.baseUrl}${path}`);
  }

  upload<T>(path: string, formData: FormData): Observable<T> {
    const headers = new HttpHeaders();
    headers.delete('Content-Type');
    return this.http.post<T>(`${this.baseUrl}${path}`, formData, { headers });
  }

  download(path: string): Observable<Blob> {
    return this.http.get(`${this.baseUrl}${path}`, {
      responseType: 'blob',
    });
  }

  private buildParams(params?: Record<string, string | number | boolean | undefined>): HttpParams {
    let httpParams = new HttpParams();

    if (params) {
      Object.entries(params).forEach(([key, value]) => {
        if (value !== undefined && value !== null && value !== '') {
          httpParams = httpParams.set(key, String(value));
        }
      });
    }

    return httpParams;
  }
}
