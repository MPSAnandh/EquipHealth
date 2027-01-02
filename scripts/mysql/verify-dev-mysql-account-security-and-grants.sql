-- ============================================================
-- Project : EquipHealth
-- File    : verify-dev-mysql-account-security-and-grants.sql
-- Purpose : Inspect security settings and explicit grants for
--           the EquipHealth development MySQL accounts
-- Type    : Read-only diagnostic script for MySQL 8.4
-- ============================================================

-- Run all three statements as a local MySQL administrator.
-- Reuse this file before and after granting privileges.
-- It reads account settings without selecting credentials.

-- 1. Check the accounts and the server settings that affect grants

-- Inspect all host entries for both project usernames.
-- Expect exactly two rows, both with Host = '127.0.0.1'.
-- Investigate missing accounts or unexpected host entries.
-- ANY means the account requires an encrypted connection.
-- N indicates that the corresponding flag is disabled.
-- Check partial_revokes to determine how MySQL interprets
-- underscores in database-level privilege assignments.
-- Check whether mandatory roles require further inspection.

SELECT
    User,
    Host,
    ssl_type,
    account_locked,
    password_expired,
    @@GLOBAL.partial_revokes AS partial_revokes,
    CASE
        WHEN COALESCE(@@GLOBAL.mandatory_roles, '') = '' THEN 'NONE'
        ELSE 'REVIEW'
    END AS mandatory_role_check
FROM mysql.user
WHERE User IN (
    'equiphealth_dev_app',
    'equiphealth_dev_migrator'
)
ORDER BY User, Host;

-- 2. Inspect application account privileges

-- Displays privileges and roles explicitly granted to the
-- MySQL account used by the Spring Boot application.

SHOW GRANTS FOR 'equiphealth_dev_app'@'127.0.0.1';

-- 3. Inspect migration account privileges

-- Displays privileges and roles explicitly granted to the
-- MySQL account used by Flyway database migrations.

SHOW GRANTS FOR 'equiphealth_dev_migrator'@'127.0.0.1';
