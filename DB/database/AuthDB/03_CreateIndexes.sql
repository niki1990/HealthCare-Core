-- ============================================================
-- Healthcare Appointment Management System
-- Microservice: Authentication & Authorization
-- Database:     AuthDB
-- Script:       03_CreateIndexes.sql
-- Description:  Non-clustered and composite indexes optimized
--               for the most frequent auth query patterns:
--               login lookup by email, token validation,
--               session management, and role resolution.
-- ============================================================

USE [AuthDB];
GO

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

-- --------------------------------------------------------
-- User table indexes
-- --------------------------------------------------------

-- Most frequent auth lookup: find user by normalized email
CREATE NONCLUSTERED INDEX [IX_User_NormalizedEmail]
    ON [dbo].[User] ([NormalizedEmail])
    INCLUDE ([UserId], [PasswordHash], [PasswordSalt], [IsActive], [IsLocked], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Username-based login
CREATE NONCLUSTERED INDEX [IX_User_Username]
    ON [dbo].[User] ([Username])
    INCLUDE ([UserId], [IsActive], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Active non-deleted users (admin listing)
CREATE NONCLUSTERED INDEX [IX_User_IsActive_IsDeleted]
    ON [dbo].[User] ([IsActive], [IsDeleted])
    INCLUDE ([UserId], [Email], [FirstName], [LastName]);
GO

-- External provider login (SSO)
CREATE NONCLUSTERED INDEX [IX_User_ExternalProvider_ExternalId]
    ON [dbo].[User] ([ExternalProvider], [ExternalId])
    WHERE [ExternalProvider] IS NOT NULL AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- Role table indexes
-- --------------------------------------------------------

-- Role name lookup (assignment UI)
CREATE NONCLUSTERED INDEX [IX_Role_RoleName]
    ON [dbo].[Role] ([RoleName])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- UserRole table indexes
-- --------------------------------------------------------

-- Get all roles for a user (authorization check on every request)
CREATE NONCLUSTERED INDEX [IX_UserRole_UserId]
    ON [dbo].[UserRole] ([UserId])
    INCLUDE ([RoleId], [AssignedDate], [ExpiryDate], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Get all users in a role (admin role management)
CREATE NONCLUSTERED INDEX [IX_UserRole_RoleId]
    ON [dbo].[UserRole] ([RoleId])
    INCLUDE ([UserId], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- RolePermission table indexes
-- --------------------------------------------------------

-- Get all permissions for a role (policy evaluation)
CREATE NONCLUSTERED INDEX [IX_RolePermission_RoleId]
    ON [dbo].[RolePermission] ([RoleId])
    INCLUDE ([PermissionId], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- RefreshToken table indexes
-- --------------------------------------------------------

-- Token validation by hash (most frequent refresh flow)
CREATE NONCLUSTERED INDEX [IX_RefreshToken_TokenHash]
    ON [dbo].[RefreshToken] ([TokenHash])
    INCLUDE ([UserId], [IsRevoked], [ExpiresAt], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Get all active tokens for a user (logout all devices)
CREATE NONCLUSTERED INDEX [IX_RefreshToken_UserId_IsRevoked]
    ON [dbo].[RefreshToken] ([UserId], [IsRevoked])
    INCLUDE ([ExpiresAt], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Cleanup job: find expired tokens
CREATE NONCLUSTERED INDEX [IX_RefreshToken_ExpiresAt]
    ON [dbo].[RefreshToken] ([ExpiresAt])
    WHERE [IsRevoked] = 0 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- UserSession table indexes
-- --------------------------------------------------------

-- Session lookup by token (every authenticated API call)
CREATE NONCLUSTERED INDEX [IX_UserSession_SessionToken]
    ON [dbo].[UserSession] ([SessionToken])
    INCLUDE ([UserId], [IsActive], [LastActivityAt], [IsDeleted])
    WHERE [IsDeleted] = 0;
GO

-- Active sessions per user
CREATE NONCLUSTERED INDEX [IX_UserSession_UserId_IsActive]
    ON [dbo].[UserSession] ([UserId], [IsActive])
    INCLUDE ([LoginAt], [LastActivityAt], [IpAddress])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- PasswordResetToken table indexes
-- --------------------------------------------------------

-- Validate reset token by hash
CREATE NONCLUSTERED INDEX [IX_PasswordResetToken_TokenHash]
    ON [dbo].[PasswordResetToken] ([TokenHash])
    INCLUDE ([UserId], [IsUsed], [ExpiresAt])
    WHERE [IsUsed] = 0 AND [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- MfaConfiguration table indexes
-- --------------------------------------------------------

-- MFA lookup per user
CREATE NONCLUSTERED INDEX [IX_MfaConfiguration_UserId]
    ON [dbo].[MfaConfiguration] ([UserId])
    INCLUDE ([MfaType], [IsEnabled])
    WHERE [IsDeleted] = 0;
GO

-- --------------------------------------------------------
-- Permission table indexes
-- --------------------------------------------------------

-- Category-based permission listing
CREATE NONCLUSTERED INDEX [IX_Permission_Category]
    ON [dbo].[Permission] ([Category])
    WHERE [IsDeleted] = 0;
GO

PRINT 'AuthDB indexes created successfully.';
GO
