-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Authentication & Authorization
-- Database:     AuthDB
-- Script:       02_CreateTables.sql
-- Description:  Creates all tables for the Auth microservice.
--               Covers users, roles, permissions, claims,
--               refresh tokens, MFA, sessions, and audit logs.
-- ============================================================

USE [AuthDB];
GO

-- ============================================================
-- TABLE: Role
-- Why: Stores the named roles in the RBAC system (e.g., Admin,
--      Doctor, Patient, Receptionist). Roles are assigned to
--      users and linked to permissions.
-- ============================================================
CREATE TABLE [dbo].[Role]
(
    [RoleId]       UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Role_RoleId] DEFAULT (NEWSEQUENTIALID()),
    [RoleName]     NVARCHAR(100)    NOT NULL,
    [Description]  NVARCHAR(500)    NULL,
    [IsActive]     BIT              NOT NULL CONSTRAINT [DF_Role_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]  DATETIME2(7)     NOT NULL CONSTRAINT [DF_Role_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]    NVARCHAR(256)    NOT NULL,
    [UpdatedDate]  DATETIME2(7)     NOT NULL CONSTRAINT [DF_Role_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]    NVARCHAR(256)    NOT NULL,
    [IsDeleted]    BIT              NOT NULL CONSTRAINT [DF_Role_IsDeleted] DEFAULT (0),
    -- Optimistic concurrency
    [RowVersion]   ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Role] PRIMARY KEY CLUSTERED ([RoleId] ASC)
);
GO

-- ============================================================
-- TABLE: Permission
-- Why: Granular permissions that can be grouped into roles
--      (e.g., Patient.Read, Appointment.Create). Enables
--      fine-grained access control beyond simple roles.
-- ============================================================
CREATE TABLE [dbo].[Permission]
(
    [PermissionId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Permission_PermissionId] DEFAULT (NEWSEQUENTIALID()),
    [PermissionKey] NVARCHAR(200)    NOT NULL,   -- e.g., "appointment:create"
    [Category]      NVARCHAR(100)    NOT NULL,   -- e.g., "Appointment"
    [Description]   NVARCHAR(500)    NULL,
    [IsActive]      BIT              NOT NULL CONSTRAINT [DF_Permission_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_Permission_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_Permission_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_Permission_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_Permission] PRIMARY KEY CLUSTERED ([PermissionId] ASC),
    CONSTRAINT [UQ_Permission_PermissionKey] UNIQUE NONCLUSTERED ([PermissionKey])
);
GO

-- ============================================================
-- TABLE: RolePermission
-- Why: Many-to-many junction table linking roles to their
--      granted permissions. Supports role composition.
-- ============================================================
CREATE TABLE [dbo].[RolePermission]
(
    [RolePermissionId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_RolePermission_Id] DEFAULT (NEWSEQUENTIALID()),
    [RoleId]           UNIQUEIDENTIFIER NOT NULL,
    [PermissionId]     UNIQUEIDENTIFIER NOT NULL,
    -- Standard audit columns
    [CreatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_RolePermission_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]        NVARCHAR(256)    NOT NULL,
    [UpdatedDate]      DATETIME2(7)     NOT NULL CONSTRAINT [DF_RolePermission_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]        NVARCHAR(256)    NOT NULL,
    [IsDeleted]        BIT              NOT NULL CONSTRAINT [DF_RolePermission_IsDeleted] DEFAULT (0),
    [RowVersion]       ROWVERSION       NOT NULL,

    CONSTRAINT [PK_RolePermission] PRIMARY KEY CLUSTERED ([RolePermissionId] ASC),
    CONSTRAINT [FK_RolePermission_Role] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Role]([RoleId]),
    CONSTRAINT [FK_RolePermission_Permission] FOREIGN KEY ([PermissionId]) REFERENCES [dbo].[Permission]([PermissionId]),
    CONSTRAINT [UQ_RolePermission_RolePermission] UNIQUE NONCLUSTERED ([RoleId], [PermissionId])
);
GO

-- ============================================================
-- TABLE: User
-- Why: Central identity record for every system user.
--      Holds credentials and links to roles. Each microservice
--      stores its own domain data; this table is the auth
--      identity source of truth.
-- ============================================================
CREATE TABLE [dbo].[User]
(
    [UserId]               UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_User_UserId] DEFAULT (NEWSEQUENTIALID()),
    [Username]             NVARCHAR(256)    NOT NULL,
    [Email]                NVARCHAR(320)    NOT NULL,
    [NormalizedEmail]      NVARCHAR(320)    NOT NULL,   -- Upper-cased for fast lookup
    [PasswordHash]         NVARCHAR(1024)   NOT NULL,
    [PasswordSalt]         NVARCHAR(256)    NOT NULL,
    [FirstName]            NVARCHAR(100)    NOT NULL,
    [LastName]             NVARCHAR(100)    NOT NULL,
    [PhoneNumber]          NVARCHAR(20)     NULL,
    [PhoneNumberConfirmed] BIT              NOT NULL CONSTRAINT [DF_User_PhoneNumberConfirmed] DEFAULT (0),
    [EmailConfirmed]       BIT              NOT NULL CONSTRAINT [DF_User_EmailConfirmed] DEFAULT (0),
    [IsActive]             BIT              NOT NULL CONSTRAINT [DF_User_IsActive] DEFAULT (1),
    [IsLocked]             BIT              NOT NULL CONSTRAINT [DF_User_IsLocked] DEFAULT (0),
    [LockoutEnd]           DATETIME2(7)     NULL,
    [FailedLoginAttempts]  INT              NOT NULL CONSTRAINT [DF_User_FailedLoginAttempts] DEFAULT (0),
    [LastLoginDate]        DATETIME2(7)     NULL,
    [LastPasswordChangedDate] DATETIME2(7) NULL,
    [ExternalId]           NVARCHAR(256)    NULL,   -- ID from external identity provider
    [ExternalProvider]     NVARCHAR(100)    NULL,   -- e.g., "Google", "Microsoft"
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_User_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_User_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_User_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_User] PRIMARY KEY CLUSTERED ([UserId] ASC),
    CONSTRAINT [UQ_User_Email] UNIQUE NONCLUSTERED ([NormalizedEmail]),
    CONSTRAINT [UQ_User_Username] UNIQUE NONCLUSTERED ([Username]),
    CONSTRAINT [CK_User_Email] CHECK ([Email] LIKE '%@%.%'),
    CONSTRAINT [CK_User_FailedLoginAttempts] CHECK ([FailedLoginAttempts] >= 0)
);
GO

-- ============================================================
-- TABLE: UserRole
-- Why: Many-to-many junction that assigns roles to users.
--      A user may hold multiple roles (e.g., a doctor who
--      is also an admin).
-- ============================================================
CREATE TABLE [dbo].[UserRole]
(
    [UserRoleId]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_UserRole_UserRoleId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]      UNIQUEIDENTIFIER NOT NULL,
    [RoleId]      UNIQUEIDENTIFIER NOT NULL,
    [AssignedDate] DATETIME2(7)    NOT NULL CONSTRAINT [DF_UserRole_AssignedDate] DEFAULT (SYSUTCDATETIME()),
    [ExpiryDate]  DATETIME2(7)     NULL,   -- Optional time-limited roles
    -- Standard audit columns
    [CreatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserRole_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]   NVARCHAR(256)    NOT NULL,
    [UpdatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserRole_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]   NVARCHAR(256)    NOT NULL,
    [IsDeleted]   BIT              NOT NULL CONSTRAINT [DF_UserRole_IsDeleted] DEFAULT (0),
    [RowVersion]  ROWVERSION       NOT NULL,

    CONSTRAINT [PK_UserRole] PRIMARY KEY CLUSTERED ([UserRoleId] ASC),
    CONSTRAINT [FK_UserRole_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId]),
    CONSTRAINT [FK_UserRole_Role] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Role]([RoleId]),
    CONSTRAINT [UQ_UserRole_UserRole] UNIQUE NONCLUSTERED ([UserId], [RoleId])
);
GO

-- ============================================================
-- TABLE: UserClaim
-- Why: Stores additional user attributes as key-value claims
--      (e.g., department, specialty, license number).
--      Used to enrich JWT tokens without bloating the User table.
-- ============================================================
CREATE TABLE [dbo].[UserClaim]
(
    [UserClaimId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_UserClaim_UserClaimId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]      UNIQUEIDENTIFIER NOT NULL,
    [ClaimType]   NVARCHAR(256)    NOT NULL,
    [ClaimValue]  NVARCHAR(1024)   NOT NULL,
    -- Standard audit columns
    [CreatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserClaim_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]   NVARCHAR(256)    NOT NULL,
    [UpdatedDate] DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserClaim_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]   NVARCHAR(256)    NOT NULL,
    [IsDeleted]   BIT              NOT NULL CONSTRAINT [DF_UserClaim_IsDeleted] DEFAULT (0),
    [RowVersion]  ROWVERSION       NOT NULL,

    CONSTRAINT [PK_UserClaim] PRIMARY KEY CLUSTERED ([UserClaimId] ASC),
    CONSTRAINT [FK_UserClaim_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId])
);
GO

-- ============================================================
-- TABLE: RefreshToken
-- Why: Stores hashed refresh tokens issued during login.
--      Enables silent re-authentication without re-entering
--      credentials, and supports token rotation & revocation.
-- ============================================================
CREATE TABLE [dbo].[RefreshToken]
(
    [RefreshTokenId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_RefreshToken_RefreshTokenId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]         UNIQUEIDENTIFIER NOT NULL,
    [TokenHash]      NVARCHAR(512)    NOT NULL,   -- SHA-256 hash, never plaintext
    [DeviceInfo]     NVARCHAR(512)    NULL,        -- Browser/device fingerprint
    [IpAddress]      NVARCHAR(45)     NULL,        -- IPv4 or IPv6
    [IssuedAt]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_RefreshToken_IssuedAt] DEFAULT (SYSUTCDATETIME()),
    [ExpiresAt]      DATETIME2(7)     NOT NULL,
    [RevokedAt]      DATETIME2(7)     NULL,
    [ReplacedByTokenHash] NVARCHAR(512) NULL,     -- Token rotation chain
    [IsRevoked]      BIT              NOT NULL CONSTRAINT [DF_RefreshToken_IsRevoked] DEFAULT (0),
    -- Standard audit columns
    [CreatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_RefreshToken_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]      NVARCHAR(256)    NOT NULL,
    [UpdatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_RefreshToken_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]      NVARCHAR(256)    NOT NULL,
    [IsDeleted]      BIT              NOT NULL CONSTRAINT [DF_RefreshToken_IsDeleted] DEFAULT (0),
    [RowVersion]     ROWVERSION       NOT NULL,

    CONSTRAINT [PK_RefreshToken] PRIMARY KEY CLUSTERED ([RefreshTokenId] ASC),
    CONSTRAINT [FK_RefreshToken_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId]),
    CONSTRAINT [CK_RefreshToken_Expiry] CHECK ([ExpiresAt] > [IssuedAt])
);
GO

-- ============================================================
-- TABLE: MfaConfiguration
-- Why: Stores per-user MFA settings. Healthcare systems
--      require MFA for HIPAA compliance. Supports TOTP
--      (authenticator apps) and SMS-based codes.
-- ============================================================
CREATE TABLE [dbo].[MfaConfiguration]
(
    [MfaConfigId]    UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_MfaConfiguration_MfaConfigId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]         UNIQUEIDENTIFIER NOT NULL,
    [MfaType]        NVARCHAR(50)     NOT NULL,   -- 'TOTP', 'SMS', 'Email'
    [SecretKey]      NVARCHAR(512)    NULL,        -- Encrypted TOTP secret
    [IsEnabled]      BIT              NOT NULL CONSTRAINT [DF_MfaConfiguration_IsEnabled] DEFAULT (0),
    [BackupCodesJson] NVARCHAR(MAX)   NULL,        -- JSON array of hashed backup codes
    -- Standard audit columns
    [CreatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_MfaConfiguration_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]      NVARCHAR(256)    NOT NULL,
    [UpdatedDate]    DATETIME2(7)     NOT NULL CONSTRAINT [DF_MfaConfiguration_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]      NVARCHAR(256)    NOT NULL,
    [IsDeleted]      BIT              NOT NULL CONSTRAINT [DF_MfaConfiguration_IsDeleted] DEFAULT (0),
    [RowVersion]     ROWVERSION       NOT NULL,

    CONSTRAINT [PK_MfaConfiguration] PRIMARY KEY CLUSTERED ([MfaConfigId] ASC),
    CONSTRAINT [FK_MfaConfiguration_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId]),
    CONSTRAINT [CK_MfaConfiguration_MfaType] CHECK ([MfaType] IN ('TOTP', 'SMS', 'Email')),
    CONSTRAINT [UQ_MfaConfiguration_UserMfaType] UNIQUE NONCLUSTERED ([UserId], [MfaType])
);
GO

-- ============================================================
-- TABLE: UserSession
-- Why: Tracks active login sessions. Enables server-side
--      session invalidation (logout all devices), concurrent
--      session limits, and suspicious login detection.
-- ============================================================
CREATE TABLE [dbo].[UserSession]
(
    [SessionId]     UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_UserSession_SessionId] DEFAULT (NEWSEQUENTIALID()),
    [UserId]        UNIQUEIDENTIFIER NOT NULL,
    [SessionToken]  NVARCHAR(512)    NOT NULL,   -- Hashed session identifier
    [IpAddress]     NVARCHAR(45)     NULL,
    [UserAgent]     NVARCHAR(1024)   NULL,
    [DeviceType]    NVARCHAR(100)    NULL,        -- 'Mobile', 'Desktop', 'Tablet'
    [LoginAt]       DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserSession_LoginAt] DEFAULT (SYSUTCDATETIME()),
    [LastActivityAt] DATETIME2(7)   NOT NULL CONSTRAINT [DF_UserSession_LastActivityAt] DEFAULT (SYSUTCDATETIME()),
    [LogoutAt]      DATETIME2(7)     NULL,
    [IsActive]      BIT              NOT NULL CONSTRAINT [DF_UserSession_IsActive] DEFAULT (1),
    -- Standard audit columns
    [CreatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserSession_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]     NVARCHAR(256)    NOT NULL,
    [UpdatedDate]   DATETIME2(7)     NOT NULL CONSTRAINT [DF_UserSession_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]     NVARCHAR(256)    NOT NULL,
    [IsDeleted]     BIT              NOT NULL CONSTRAINT [DF_UserSession_IsDeleted] DEFAULT (0),
    [RowVersion]    ROWVERSION       NOT NULL,

    CONSTRAINT [PK_UserSession] PRIMARY KEY CLUSTERED ([SessionId] ASC),
    CONSTRAINT [FK_UserSession_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId])
);
GO

-- ============================================================
-- TABLE: PasswordResetToken
-- Why: Stores time-limited password reset tokens for the
--      "Forgot Password" flow. Tokens are hashed and
--      single-use to prevent replay attacks.
-- ============================================================
CREATE TABLE [dbo].[PasswordResetToken]
(
    [PasswordResetTokenId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PasswordResetToken_Id] DEFAULT (NEWSEQUENTIALID()),
    [UserId]               UNIQUEIDENTIFIER NOT NULL,
    [TokenHash]            NVARCHAR(512)    NOT NULL,
    [ExpiresAt]            DATETIME2(7)     NOT NULL,
    [UsedAt]               DATETIME2(7)     NULL,
    [IsUsed]               BIT              NOT NULL CONSTRAINT [DF_PasswordResetToken_IsUsed] DEFAULT (0),
    [IpAddress]            NVARCHAR(45)     NULL,
    -- Standard audit columns
    [CreatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PasswordResetToken_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]            NVARCHAR(256)    NOT NULL,
    [UpdatedDate]          DATETIME2(7)     NOT NULL CONSTRAINT [DF_PasswordResetToken_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]            NVARCHAR(256)    NOT NULL,
    [IsDeleted]            BIT              NOT NULL CONSTRAINT [DF_PasswordResetToken_IsDeleted] DEFAULT (0),
    [RowVersion]           ROWVERSION       NOT NULL,

    CONSTRAINT [PK_PasswordResetToken] PRIMARY KEY CLUSTERED ([PasswordResetTokenId] ASC),
    CONSTRAINT [FK_PasswordResetToken_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId]),
    CONSTRAINT [CK_PasswordResetToken_Expiry] CHECK ([ExpiresAt] > [CreatedDate])
);
GO

-- ============================================================
-- TABLE: EmailVerificationToken
-- Why: Stores email confirmation tokens sent during
--      registration. Required for HIPAA-compliant user
--      onboarding to verify communication channels.
-- ============================================================
CREATE TABLE [dbo].[EmailVerificationToken]
(
    [EmailVerificationTokenId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_EmailVerificationToken_Id] DEFAULT (NEWSEQUENTIALID()),
    [UserId]                   UNIQUEIDENTIFIER NOT NULL,
    [Email]                    NVARCHAR(320)    NOT NULL,
    [TokenHash]                NVARCHAR(512)    NOT NULL,
    [ExpiresAt]                DATETIME2(7)     NOT NULL,
    [VerifiedAt]               DATETIME2(7)     NULL,
    [IsVerified]               BIT              NOT NULL CONSTRAINT [DF_EmailVerificationToken_IsVerified] DEFAULT (0),
    -- Standard audit columns
    [CreatedDate]              DATETIME2(7)     NOT NULL CONSTRAINT [DF_EmailVerificationToken_CreatedDate] DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]                NVARCHAR(256)    NOT NULL,
    [UpdatedDate]              DATETIME2(7)     NOT NULL CONSTRAINT [DF_EmailVerificationToken_UpdatedDate] DEFAULT (SYSUTCDATETIME()),
    [UpdatedBy]                NVARCHAR(256)    NOT NULL,
    [IsDeleted]                BIT              NOT NULL CONSTRAINT [DF_EmailVerificationToken_IsDeleted] DEFAULT (0),
    [RowVersion]               ROWVERSION       NOT NULL,

    CONSTRAINT [PK_EmailVerificationToken] PRIMARY KEY CLUSTERED ([EmailVerificationTokenId] ASC),
    CONSTRAINT [FK_EmailVerificationToken_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[User]([UserId])
);
GO

PRINT 'AuthDB tables created successfully.';
GO
