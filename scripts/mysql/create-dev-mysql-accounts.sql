-- ============================================================
-- Project : EquipHealth
-- File    : create-dev-mysql-accounts.sql
-- Purpose : Create separate MySQL accounts for Flyway migrations
--           and the Spring Boot application in local development
-- Type    : One-time account provisioning script for MySQL 8.4
-- ============================================================

-- 1. Before execution

-- Run once on the local development MySQL server using an
-- encrypted administrative connection with the global
-- CREATE USER privilege.
-- MySQL accounts belong to the server.
--
-- Confirm that neither target account already exists at
-- 127.0.0.1 before executing this script.
--
-- MySQL returns both generated passwords in plain text.
-- Store them separately in a password manager.
-- Never share or commit the generated passwords.

-- 2. Create the migration and application accounts

-- The migrator will apply versioned changes to the database schema.
-- The application will access data during normal operation.
-- Each account accepts connections from the IPv4 loopback address.
-- MySQL generates a password for each account. REQUIRE SSL applies
-- to both accounts. If either account exists, the statement fails
-- without creating the other account. No privileges are granted here.

CREATE USER
    'equiphealth_dev_migrator'@'127.0.0.1'
        IDENTIFIED BY RANDOM PASSWORD,
    'equiphealth_dev_app'@'127.0.0.1'
        IDENTIFIED BY RANDOM PASSWORD
REQUIRE SSL;

-- 3. Verify without exposing passwords

-- After saving both credentials, close the results and run
-- list-equiphealth-databases-and-accounts.sql separately.
-- Check the two account names, their hosts and lock status.
