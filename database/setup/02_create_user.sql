-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 02: create the PDB admin user and grant the DBA role.
-- Run as SYSDBA in the root container, then the script switches to the PDB.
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

ALTER SESSION SET CONTAINER = &pdb_name;
SHOW CON_NAME;

CREATE USER &admin_user IDENTIFIED BY "&first_name";
GRANT DBA TO &admin_user;
-- Lab-only password convention (first name). Never use weak passwords on a real system.

-- Connect as the new user to the PDB and confirm the connection (take a screenshot here).
CONNECT &admin_user/"&first_name"@//&db_host:&db_port/&pdb_name
SHOW USER;
SHOW CON_NAME;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
