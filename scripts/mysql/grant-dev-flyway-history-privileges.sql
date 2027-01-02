-- ============================================================
-- Project : EquipHealth
-- File    : grant-dev-flyway-history-privileges.sql
-- Purpose : Grant initial privileges on the Flyway schema
--           history table to the local development migrator
-- Type    : Development privilege setup for MySQL 8.4
-- ============================================================

-- 1. Before execution

-- Use an encrypted administrative connection to the local server.
-- The administrator should have CREATE, SELECT, INSERT and
-- GRANT OPTION privileges covering the target table.
-- Confirm that equiphealth_dev and the local migration
-- account already exist.
-- Inspect the current grants using the diagnostic script
-- referenced in section 3.

-- 2. Grant initial access to the Flyway schema history table

-- CREATE permits the migrator to create the history table.
-- SELECT permits reading existing migration records.
-- INSERT permits recording new migration results.
--
-- The table-level grant restricts these privileges to
-- equiphealth_dev.flyway_schema_history.
-- The Spring Boot application account remains unchanged.

GRANT CREATE, SELECT, INSERT
ON `equiphealth_dev`.`flyway_schema_history`
TO 'equiphealth_dev_migrator'@'127.0.0.1';

-- 3. Verify the granted privileges

-- Run verify-dev-mysql-account-security-and-grants.sql separately.
-- Confirm that the migrator has CREATE, SELECT and INSERT
-- privileges on equiphealth_dev.flyway_schema_history.
-- Compare the application account grants with their previous
-- values to confirm that they remain unchanged.
