-- ============================================================
-- Project : EquipHealth
-- File    : verify-environment.sql
-- Purpose : Verify MySQL server and connection configuration
-- Type    : Read-only diagnostic script
-- ============================================================

-- 1. Server version
SELECT VERSION();

-- 2. Connection identity
SELECT USER();
SELECT CURRENT_USER();

-- 3. Database and session information
SELECT DATABASE();
SELECT CONNECTION_ID();

-- 4. Network configuration
SELECT @@port;

-- 5. Storage engine
SELECT @@default_storage_engine;

-- 6. Character set and collation
SELECT @@character_set_connection;
SELECT @@collation_connection;

-- 7. Transaction configuration
SELECT @@autocommit;

-- 8. Connection encryption
SHOW SESSION STATUS LIKE 'Ssl_cipher';

-- 9. Available databases
SHOW DATABASES;
