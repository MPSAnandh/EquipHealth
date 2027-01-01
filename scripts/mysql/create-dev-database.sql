-- ============================================================
-- Project : EquipHealth
-- File    : create-dev-database.sql
-- Purpose : Create the EquipHealth development database
--           with explicit character set and collation defaults
-- Type    : One-time database provisioning script
-- ============================================================

-- Run once on the local development MySQL server using an
-- account with the CREATE privilege for equiphealth_dev.
-- Confirm that the database does not already exist.
-- For subsequent verification, run only the SELECT
-- statement in section 2.

-- 1. Create the development database

-- Creates the database used by the local development environment.
-- Uses utf8mb4 to support Unicode characters.
-- Uses utf8mb4_0900_bin for case-sensitive comparisons by default.
-- Fails if the database already exists to prevent silently
-- accepting an existing database with unexpected settings.
CREATE DATABASE equiphealth_dev
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_bin;

-- 2. Verify the database configuration

-- Returns the database name, default character set and
-- default collation to confirm the provisioned configuration.
SELECT
    SCHEMA_NAME,
    DEFAULT_CHARACTER_SET_NAME,
    DEFAULT_COLLATION_NAME
FROM information_schema.SCHEMATA
WHERE SCHEMA_NAME = 'equiphealth_dev';
