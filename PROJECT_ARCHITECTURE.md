# Healthcare EMR Platform - Project Architecture

## System Overview

A full-stack **Healthcare Appointment & Electronic Medical Record (EMR)** platform built with:
- **Frontend:** Angular 20 (Standalone Components, Signals, Reactive Forms)
- **Backend:** .NET 10 Microservices (Clean Architecture, CQRS + MediatR)
- **Database:** SQL Server (database-per-service pattern)
- **Cache:** Redis
- **API Gateway:** YARP Reverse Proxy

---

## High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         FRONTEND (Angular 20)                           │
│                         http://localhost:4200                            │
└───────────────────────────────┬─────────────────────────────────────────┘
                                │ HTTP (Proxy)
                                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    API GATEWAY (YARP Reverse Proxy)                      │
│                         http://localhost:5100                            │
│  • JWT Validation        • Rate Limiting (Fixed + Sliding Window)       │
│  • CORS Policy           • Request Routing                              │
│  • Security Headers      • Health Checks                                │
└────┬──────────┬──────────┬──────────┬──────────┬──────────┬─────────────┘
     │          │          │          │          │          │
     ▼          ▼          ▼          ▼          ▼          ▼
┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐
│  Auth  │ │Patient │ │ Doctor │ │Appoint.│ │Billing │ │Notific.│
│ :5101  │ │ :5103  │ │ :5104  │ │ :5102  │ │ :5105  │ │ :5106  │
└───┬────┘ └───┬────┘ └───┬────┘ └───┬────┘ └───┬────┘ └───┬────┘
    │          │          │          │          │          │
    ▼          ▼          ▼          ▼          ▼          ▼
┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐
│ AuthDB │ │Patient │ │Doctor  │ │Appoint.│ │Billing │ │Notif.  │
│        │ │  DB    │ │  DB    │ │  DB    │ │  DB    │ │  DB    │
└────────┘ └────────┘ └────────┘ └────────┘ └────────┘ └────────┘
                              SQL Server
                         ┌──────────────┐
                         │    Redis     │
                         │  (Caching)   │
                         └──────────────┘
```

---

## Angular Frontend Architecture

```
HealthCareUI/
├── angular.json                    # Angular CLI workspace config
├── package.json                    # Dependencies & scripts
├── tsconfig.json                   # TypeScript config with path aliases
├── proxy.conf.json                 # Dev proxy → API Gateway (localhost:5100)
│
├── src/
│   ├── main.ts                     # Bootstrap entry point
│   ├── index.html                  # SPA shell
│   │
│   ├── environments/
│   │   ├── environment.ts          # Default environment
│   │   ├── environment.development.ts
│   │   └── environment.production.ts
│   │
│   ├── styles/
│   │   ├── styles.scss             # Global entry point
│   │   ├── _variables.scss         # Design tokens (colors, spacing, breakpoints)
│   │   ├── _mixins.scss            # Reusable SCSS mixins (responsive, card, flex)
│   │   ├── _theme.scss             # Light/Dark theme CSS variables
│   │   ├── _typography.scss        # Font sizes, headings, links
│   │   ├── _reset.scss             # Browser reset
│   │   ├── _utilities.scss         # Utility classes (flex, margin, padding)
│   │   └── _layout.scss            # Page containers, form layouts
│   │
│   └── app/
│       ├── app.component.ts        # Root component (just <router-outlet>)
│       ├── app.config.ts           # Application config (providers, interceptors)
│       ├── app.routes.ts           # Top-level lazy-loaded routes
│       │
│       ├── core/                   # Singleton services, one instance app-wide
│       │   ├── constants/
│       │   │   ├── api.constants.ts        # All API endpoint paths
│       │   │   └── app.constants.ts        # App config, storage keys, validation msgs
│       │   │
│       │   ├── enums/
│       │   │   └── app.enums.ts            # UserRole, AppointmentStatus, InvoiceStatus...
│       │   │
│       │   ├── guards/
│       │   │   ├── auth.guard.ts           # Protect authenticated routes
│       │   │   ├── no-auth.guard.ts        # Redirect logged-in users from /auth
│       │   │   ├── role.guard.ts           # Route-level role check
│       │   │   └── permission.guard.ts     # Route-level permission check
│       │   │
│       │   ├── interceptors/
│       │   │   ├── auth.interceptor.ts     # Attach JWT + auto-refresh on 401
│       │   │   ├── error.interceptor.ts    # Global HTTP error → user-friendly messages
│       │   │   ├── logging.interceptor.ts  # Log request duration, flag slow requests
│       │   │   └── correlation-id.interceptor.ts  # Add X-Correlation-Id header
│       │   │
│       │   ├── models/
│       │   │   ├── auth.model.ts           # LoginRequest, AuthResponse, UserDto
│       │   │   ├── patient.model.ts        # PatientDto, PatientDetailDto, CreateRequest
│       │   │   ├── doctor.model.ts         # DoctorDto, DoctorListDto, CreateRequest
│       │   │   ├── appointment.model.ts    # AppointmentDto, BookAppointmentRequest
│       │   │   ├── billing.model.ts        # InvoiceDto, InvoiceLineItemDto
│       │   │   ├── notification.model.ts   # NotificationDto, InAppNotificationDto
│       │   │   └── common.model.ts         # PagedResult<T>, TableColumn, MenuItem
│       │   │
│       │   ├── services/
│       │   │   ├── api.service.ts          # Generic HTTP client wrapper (get, post, put, delete)
│       │   │   ├── auth.service.ts         # Login, logout, refresh token, permissions
│       │   │   ├── storage.service.ts      # localStorage/sessionStorage abstraction
│       │   │   ├── logger.service.ts       # Enterprise logger (debug/info/warn/error buffer)
│       │   │   ├── notification.service.ts # MatSnackBar wrapper (success/error/warning/info)
│       │   │   ├── theme.service.ts        # Dark/Light mode toggle with persistence
│       │   │   └── session.service.ts      # Inactivity timeout, warning, auto-logout
│       │   │
│       │   ├── stores/                     # Angular Signals-based state management
│       │   │   ├── auth.store.ts           # User state, login/register/logout actions
│       │   │   ├── patient.store.ts        # Patient list, pagination, CRUD
│       │   │   ├── doctor.store.ts         # Doctor list, selected doctor
│       │   │   ├── appointment.store.ts    # Appointments, today's schedule
│       │   │   ├── notification.store.ts   # In-app notifications, unread count
│       │   │   └── dashboard.store.ts      # KPI aggregation
│       │   │
│       │   └── utils/
│       │       ├── validators.util.ts      # Custom form validators (email, phone, password)
│       │       ├── date.util.ts            # Date formatting, age calculation, relative time
│       │       └── string.util.ts          # Truncate, initials, currency format, masking
│       │
│       ├── shared/                 # Reusable UI components (imported per-feature)
│       │   ├── index.ts                    # Barrel export file
│       │   │
│       │   ├── components/
│       │   │   ├── data-table/             # Enterprise grid (sort, filter, paginate, select, actions)
│       │   │   ├── page-header/            # Title + subtitle + breadcrumbs + primary action
│       │   │   ├── search-box/             # Debounced search input
│       │   │   ├── loading-spinner/        # Overlay or inline spinner
│       │   │   ├── confirm-dialog/         # Reusable confirmation modal
│       │   │   ├── status-badge/           # Color-coded status pills (Active, Pending, etc.)
│       │   │   ├── empty-state/            # No data illustration + action button
│       │   │   ├── breadcrumb/             # Navigation breadcrumbs
│       │   │   ├── form-validation/        # Inline validation error display
│       │   │   ├── card/
│       │   │   │   └── stat-card.component.ts  # KPI card with icon, value, trend
│       │   │   └── errors/
│       │   │       ├── not-found/          # 404 page
│       │   │       ├── forbidden/          # 403 page
│       │   │       └── server-error/       # 500 page
│       │   │
│       │   ├── directives/
│       │   │   ├── has-role.directive.ts           # *hcHasRole="'Admin'" structural directive
│       │   │   └── has-permission.directive.ts     # *hcHasPermission="'patient:read'"
│       │   │
│       │   ├── pipes/
│       │   │   ├── relative-time.pipe.ts   # "5 minutes ago"
│       │   │   ├── initials.pipe.ts        # "John Doe" → "JD"
│       │   │   ├── truncate.pipe.ts        # Long text → "Long te..."
│       │   │   └── full-name.pipe.ts       # firstName + middleName + lastName
│       │   │
│       │   └── services/
│       │       └── dialog.service.ts       # Confirm, confirmDelete, confirmAction
│       │
│       ├── layout/                 # App shell (authenticated area wrapper)
│       │   ├── layout.component.ts         # Sidebar + Header + Content + Footer
│       │   ├── header/
│       │   │   └── header.component.ts     # Top bar: menu toggle, theme, notifications, profile
│       │   ├── sidebar/
│       │   │   └── sidebar.component.ts    # Nav menu, role-based items, collapse toggle
│       │   └── footer/
│       │       └── footer.component.ts     # Copyright, version
│       │
│       └── features/               # Lazy-loaded feature modules
│           ├── auth/
│           │   ├── auth.routes.ts
│           │   └── pages/
│           │       ├── login/              # Email + password, remember me, error display
│           │       ├── register/           # Multi-field registration with password strength
│           │       ├── forgot-password/    # Email → success state
│           │       └── reset-password/     # Token-based password reset
│           │
│           ├── dashboard/
│           │   ├── dashboard.routes.ts
│           │   └── dashboard.component.ts  # KPI cards, today's timeline, quick actions
│           │
│           ├── patient/
│           │   ├── patient.routes.ts
│           │   └── pages/
│           │       ├── patient-list/       # DataTable + search + pagination
│           │       ├── patient-detail/     # Profile + tabs (contacts, allergies, meds)
│           │       └── patient-form/       # 3-step stepper (personal → contact → address)
│           │
│           ├── doctor/
│           │   ├── doctor.routes.ts
│           │   └── pages/
│           │       ├── doctor-list/        # DataTable with specialty, fee, status
│           │       ├── doctor-detail/      # Profile card + tabs (overview, schedule)
│           │       └── doctor-form/        # Doctor registration form
│           │
│           ├── appointment/
│           │   ├── appointment.routes.ts
│           │   └── pages/
│           │       ├── appointment-list/   # DataTable with status badges
│           │       ├── appointment-detail/ # Full appointment info
│           │       └── book-appointment/   # 3-step wizard (patient+doctor → schedule → confirm)
│           │
│           ├── billing/
│           │   ├── billing.routes.ts
│           │   └── pages/
│           │       ├── invoice-list/       # Summary cards + DataTable
│           │       ├── invoice-detail/     # Invoice view with line items
│           │       └── invoice-form/       # Dynamic line items, auto-calculated totals
│           │
│           ├── notification/
│           │   ├── notification.routes.ts
│           │   └── pages/
│           │       └── notification-list/  # Tabbed (All/Unread/Read), mark as read
│           │
│           ├── reports/
│           │   └── reports.routes.ts
│           │
│           └── admin/
│               └── admin.routes.ts         # Role-guarded (Admin only)
```

---

## .NET Microservices Architecture

```
HealthCareAPI/
├── HealthCareAPI.slnx                      # Solution file
├── Directory.Build.props                   # Shared MSBuild properties
├── Directory.Packages.props                # Central package version management
├── docker-compose.yml                      # Local infrastructure (SQL, Redis, all services)
├── global.json                             # .NET SDK version pinning
│
├── src/
│   ├── Gateway/
│   │   └── ApiGateway/                     # YARP-based API Gateway
│   │       ├── Program.cs                  # YARP + JWT + CORS + Rate Limiting + Health Checks
│   │       ├── appsettings.json            # Route definitions, cluster config
│   │       └── Dockerfile
│   │
│   ├── SharedKernel/                       # Cross-cutting concerns (shared NuGet-style)
│   │   ├── Domain/
│   │   │   └── BaseEntity.cs              # Id, CreatedDate, UpdatedDate, IsDeleted, RowVersion
│   │   ├── Application/
│   │   │   ├── Result.cs                  # Result<T> pattern (IsSuccess, Value, Errors)
│   │   │   └── PagedResult.cs             # Generic paginated response
│   │   ├── Infrastructure/
│   │   │   ├── Extensions/
│   │   │   │   └── ServiceCollectionExtensions.cs  # Shared JWT auth registration
│   │   │   └── Middleware/
│   │   │       ├── GlobalExceptionHandlerMiddleware.cs
│   │   │       ├── RequestLoggingContextMiddleware.cs
│   │   │       ├── RequestTimingMiddleware.cs
│   │   │       ├── IdempotencyMiddleware.cs
│   │   │       └── ApiVersionHeaderMiddleware.cs
│   │   └── Audit/
│   │       └── ApiAccessLoggingMiddleware.cs
│   │
│   └── Services/
│       ├── Auth/                           # Authentication & Authorization Service
│       │   ├── Auth.Domain/
│       │   │   ├── Entities/              # User, Role, Permission, UserRole, RefreshToken
│       │   │   └── Interfaces/            # IUserRepository, IPasswordHasher, IJwtTokenGenerator
│       │   ├── Auth.Application/
│       │   │   ├── Commands/
│       │   │   │   ├── Login/             # LoginCommand + LoginHandler
│       │   │   │   ├── RegisterUser/      # RegisterUserCommand + Handler
│       │   │   │   └── RefreshToken/      # RefreshTokenCommand + Handler
│       │   │   └── DTOs/
│       │   │       └── AuthResponse.cs    # AuthResponse, UserDto, RegisterResponse
│       │   ├── Auth.Infrastructure/
│       │   │   ├── Persistence/           # AuthDbContext, EF configurations
│       │   │   ├── Repositories/          # UserRepository implementation
│       │   │   └── Services/              # PasswordHasher (PBKDF2), JwtTokenGenerator
│       │   └── Auth.API/
│       │       ├── Controllers/
│       │       │   └── AuthController.cs  # POST login, register, refresh-token
│       │       ├── Program.cs             # DI, middleware pipeline
│       │       └── Dockerfile
│       │
│       ├── Patient/                        # Patient Management Service
│       │   ├── Patient.Domain/
│       │   │   └── Entities/              # Patient, Gender, BloodType, Allergy, Medication...
│       │   ├── Patient.Application/
│       │   │   ├── Commands/
│       │   │   │   └── CreatePatient/     # CreatePatientCommand + Handler + Validator
│       │   │   ├── Queries/
│       │   │   │   ├── GetPatients/       # Paginated list query
│       │   │   │   └── GetPatientById/    # Single patient with includes
│       │   │   └── DTOs/
│       │   │       └── PatientDto.cs      # PatientDto, PatientDetailDto
│       │   ├── Patient.Infrastructure/
│       │   │   ├── Persistence/
│       │   │   │   ├── PatientDbContext.cs
│       │   │   │   └── Configurations/   # EF Fluent API configurations
│       │   │   └── Repositories/
│       │   └── Patient.API/
│       │       ├── Controllers/
│       │       │   └── PatientsController.cs  # GET (paginated), GET by ID, POST
│       │       └── Dockerfile
│       │
│       ├── Doctor/                         # Doctor Management Service (same structure)
│       ├── Appointment/                    # Appointment Scheduling Service
│       ├── Billing/                        # Invoicing & Payments Service
│       └── Notification/                   # Multi-channel Notification Service
│
├── tests/
│   ├── Auth.UnitTests/                     # Unit tests (handlers, validators)
│   └── Auth.IntegrationTests/              # Integration tests (API endpoints)
│
└── DB/
    └── database/
        ├── AuthDB/
        │   ├── 01_CreateDatabase.sql
        │   ├── 02_CreateTables.sql
        │   ├── 03_CreateIndexes.sql
        │   └── 04_SeedData.sql
        ├── PatientDB/
        ├── DoctorDB/
        ├── AppointmentDB/
        ├── BillingDB/
        ├── NotificationDB/
        └── AuditDB/
```

---

## Key Architectural Decisions (Interview Talking Points)

### 1. Why Microservices?
- **Independent deployment** — Auth team ships without waiting for Billing team
- **Technology freedom** — Each service owns its database schema
- **Fault isolation** — Patient service crash doesn't take down Billing
- **Scaling** — Appointment service scales independently during peak hours

### 2. Why YARP Gateway (not Ocelot)?
- **Microsoft-maintained**, production-proven (used by Azure)
- **Better performance** — built on .NET's HTTP infrastructure
- **Simpler config** — JSON-based route/cluster configuration
- Handles: JWT validation, CORS, rate limiting, health aggregation

### 3. Why Angular Signals (not NgRx)?
- **Less boilerplate** — No actions, reducers, effects, selectors
- **Fine-grained reactivity** — Only re-renders what changed
- **Native Angular** — No third-party dependency
- Signal Stores are simple injectable services with `signal()` + `computed()`

### 4. Why Standalone Components (not NgModules)?
- **Tree-shakeable** — Only imports what's used
- **Simpler mental model** — No module boundaries to manage
- **Better lazy loading** — Route-level code splitting per component
- Angular 20 recommendation for all new projects

### 5. CQRS + MediatR Pattern
- **Commands** (writes): `CreatePatientCommand` → `CreatePatientHandler`
- **Queries** (reads): `GetPatientsQuery` → `GetPatientsHandler`
- Separation allows read/write optimization independently
- Pipeline behaviors for: validation, logging, performance tracking

### 6. Security Architecture
```
Angular → (no token)  → /api/auth/login     → Auth Service → JWT issued
Angular → (Bearer JWT) → /api/patients       → Gateway validates → Patient Service
Angular → (expired JWT) → 401 → Interceptor → /api/auth/refresh-token → new JWT
```
- Access token: 60 min expiry
- Refresh token: 7 day expiry
- PBKDF2-SHA256 password hashing (100k iterations)
- Role-based + Permission-based authorization

### 7. Database-Per-Service Pattern
| Service | Database | Reason |
|---------|----------|--------|
| Auth | AuthDB | User credentials isolated |
| Patient | PatientDB | HIPAA compliance boundary |
| Doctor | DoctorDB | Independent schema evolution |
| Appointment | AppointmentDB | High-write optimization |
| Billing | BillingDB | Financial audit requirements |
| Notification | NotificationDB | High-throughput isolation |

### 8. Frontend State Flow
```
Component → Signal Store → API Service → HTTP Interceptor → Gateway → Microservice
     ↑          │
     └──────────┘  (signal update triggers re-render)
```

### 9. Error Handling Strategy
- **Backend**: `Result<T>` pattern (never throw from handlers)
- **Gateway**: Global exception middleware → structured error response
- **Frontend**: Error interceptor → user-friendly messages + toast notifications
- **Correlation ID**: Propagated from Angular → Gateway → Service for tracing

### 10. Performance Optimizations
| Layer | Technique |
|-------|-----------|
| Angular | Lazy loading, OnPush, Signals, route preloading |
| Gateway | Rate limiting, response caching headers |
| Services | Redis caching, pagination, indexed queries |
| Database | Covering indexes, query optimization |

---

## API Routes (Gateway → Downstream)

| Gateway Path | Downstream Service | Port |
|---|---|---|
| `/api/auth/*` | Auth Service | 5101 |
| `/api/appointments/*` | Appointment Service | 5102 |
| `/api/patients/*` | Patient Service | 5103 |
| `/api/doctors/*` | Doctor Service | 5104 |
| `/api/billing/*` | Billing Service | 5105 |
| `/api/notifications/*` | Notification Service | 5106 |

---

## How to Run Locally

```bash
# 1. Start infrastructure (SQL Server + Redis)
# Ensure SQL Server is running with databases created

# 2. Start all microservices (from HealthCareAPI/)
dotnet run --project src/Services/Auth/Auth.API --launch-profile http
dotnet run --project src/Services/Patient/Patient.API --launch-profile http
dotnet run --project src/Services/Doctor/Doctor.API --launch-profile http
dotnet run --project src/Services/Appointment/Appointment.API --launch-profile http
dotnet run --project src/Services/Billing/Billing.API --launch-profile http
dotnet run --project src/Services/Notification/Notification.API --launch-profile http
dotnet run --project src/Gateway/ApiGateway --launch-profile http

# 3. Start Angular (from HealthCareUI/)
npm install
ng serve --port 4200

# 4. Open browser
# http://localhost:4200
# Login: admin@healthcare.com / Test@1234!
```

---

## Technologies Used

| Category | Technology |
|----------|-----------|
| Frontend Framework | Angular 20 |
| UI Library | Angular Material |
| State Management | Angular Signals |
| Forms | Reactive Forms |
| Styling | SCSS with design tokens |
| Backend Framework | .NET 10 / ASP.NET Core |
| Architecture Pattern | Clean Architecture + CQRS |
| Mediator | MediatR |
| ORM | Entity Framework Core |
| Database | SQL Server |
| Cache | Redis |
| API Gateway | YARP Reverse Proxy |
| Authentication | JWT Bearer |
| Logging | Serilog (structured) |
| Containerization | Docker |
| API Documentation | Scalar (OpenAPI) |
