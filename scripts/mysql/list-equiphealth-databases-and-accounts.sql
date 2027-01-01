-- ============================================================
-- Project : EquipHealth
-- File    : list-equiphealth-databases-and-accounts.sql
-- Purpose : List EquipHealth databases and MySQL accounts
--           before or after provisioning
-- Type    : Read-only diagnostic script
-- ============================================================

-- Run both statements using a MySQL account with permission
-- to read the required columns in mysql.user.
-- Database visibility depends on the executing account's privileges.

-- 1. Project databases

-- Lists databases whose names begin with EquipHealth,
-- including their default character sets and collations.
SELECT
    SCHEMA_NAME,
    DEFAULT_CHARACTER_SET_NAME,
    DEFAULT_COLLATION_NAME
FROM information_schema.SCHEMATA
WHERE LOWER(SCHEMA_NAME) LIKE 'equiphealth%'
ORDER BY SCHEMA_NAME;

-- 2. Project MySQL accounts

-- Lists MySQL accounts whose usernames begin with EquipHealth,
-- including their host restrictions and account lock status.
SELECT
    User,
    Host,
    account_locked
FROM mysql.user
WHERE LOWER(User) LIKE 'equiphealth%'
ORDER BY User, Host;
