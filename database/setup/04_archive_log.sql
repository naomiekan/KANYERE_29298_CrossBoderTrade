-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 04: check the archive log mode (Task 4).
-- Run as SYSDBA in the root container.
-- ---- EDIT ONLY THESE VALUES (same values in every script) ----
DEFINE student_group = 'c'
DEFINE student_id    = '29298'
DEFINE first_name    = 'naomie'
DEFINE project       = 'importcost'
DEFINE pdb_name      = 'c_29298_naomie_importcost_db'
DEFINE admin_user    = 'naomie_admin'
DEFINE seed_dir      = '/opt/oracle/oradata/CDB/pdbseed/'
DEFINE pdb_dir       = '/opt/oracle/oradata/CDB/c_29298_naomie_importcost_db/'
DEFINE db_host       = 'localhost'
DEFINE db_port       = '1521'
-- ---------------------------------------------------------------
SET DEFINE ON
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

-- Why archive logging cannot be enabled for a single PDB:
-- Archive logging controls how redo log files are archived, and all PDBs in a
-- container database (CDB) share the same redo logs and the same control files.
-- Because the redo stream belongs to the whole CDB, ARCHIVELOG mode is a CDB-level
-- setting. It needs SYSDBA access and a restart (mount state) of the whole CDB.

SELECT name, log_mode, cdb FROM v$database;
ARCHIVE LOG LIST;

-- ---------------------------------------------------------------
-- LOCAL INSTALLATION ONLY. Do NOT run this on the shared lab server.
-- Remove the comment marks (--) on your own machine to enable ARCHIVELOG mode:
-- ---------------------------------------------------------------
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- SELECT name, log_mode FROM v$database;
-- ARCHIVE LOG LIST;
