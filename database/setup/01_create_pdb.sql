-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 01: create the pluggable database (PDB), open it and save its state.
-- Run as SYSDBA in the root container:  sqlplus / as sysdba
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

SHOW CON_NAME;
-- The PDB name must be 30 characters or fewer, lowercase, starting with a letter.
SELECT '&pdb_name' AS pdb_name, LENGTH('&pdb_name') AS name_length FROM dual;

-- Local administrator created with the PDB (the project admin user is made in script 02).
-- If your server uses Oracle Managed Files (db_create_file_dest is set), delete the
-- FILE_NAME_CONVERT line. Otherwise check the real paths with:
--   SELECT name FROM v$datafile WHERE con_id = 2;
CREATE PLUGGABLE DATABASE &pdb_name
  ADMIN USER pdbadmin IDENTIFIED BY "&first_name"
  ROLES = (CONNECT)
  FILE_NAME_CONVERT = ('&seed_dir', '&pdb_dir');

-- Open the PDB and save its state so it opens automatically after a restart.
ALTER PLUGGABLE DATABASE &pdb_name OPEN;
ALTER PLUGGABLE DATABASE &pdb_name SAVE STATE;

SELECT con_id, name, open_mode FROM v$pdbs WHERE name = UPPER('&pdb_name');
SELECT con_name, instance_name, state FROM dba_pdb_saved_states WHERE con_name = UPPER('&pdb_name');
