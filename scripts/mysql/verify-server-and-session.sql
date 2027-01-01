-- ============================================================
-- Project : EquipHealth
-- File    : verify-server-and-session.sql
-- Purpose : Verify MySQL server and connection configuration
-- Type    : Read-only diagnostic script
-- ============================================================

-- 1. Server version

-- Returns the version of the connected MySQL server.
SELECT VERSION();

-- 2. Connection identity

-- Returns the username supplied by the client and
-- the host from which the client connected.
SELECT USER();

-- Returns the MySQL account used for authentication
-- and privilege checking in this session.
SELECT CURRENT_USER();

-- 3. Database and session information

-- Returns the currently selected database.
-- Returns NULL if no database is selected.
SELECT DATABASE();

-- Returns the unique identifier of the current connection
-- among active connections on the MySQL server.
SELECT CONNECTION_ID();

-- 4. Network configuration

-- Returns the TCP/IP port configured for the MySQL server.
SELECT @@port;

-- 5. Storage engine

-- Returns the default storage engine used by this session
-- when creating tables without specifying a storage engine.
SELECT @@default_storage_engine;

-- 6. Character set and collation

-- Returns the character set that MySQL uses to interpret
-- statements after converting them from the client character set.
SELECT @@character_set_connection;

-- Returns the default collation used by this connection
-- for comparing character string literals.
SELECT @@collation_connection;

-- 7. Transaction configuration

-- Checks whether automatic transaction commits are enabled
-- for the current session.
-- 1 = Enabled, 0 = Disabled.
SELECT @@autocommit;

-- 8. Connection encryption

-- Displays the TLS protocol version and encryption cipher
-- negotiated for the current MySQL connection.
SHOW SESSION STATUS
WHERE Variable_name IN ('Ssl_version', 'Ssl_cipher');

-- 9. Available databases

-- Lists the databases visible to the current MySQL account
-- based on its access privileges.
SHOW DATABASES;
