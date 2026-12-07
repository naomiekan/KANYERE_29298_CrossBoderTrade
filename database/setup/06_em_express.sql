-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 06 (extra, Task 5): configure the HTTPS port of EM Express for the PDB.
-- Port format: 55xx where xx = last two digits of the student ID.
-- Run as SYSDBA.  Open afterwards: https://localhost:55xx/em  (log in as the admin user).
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
DEFINE em_port =' '5545''
-- If your server needs per-PDB ports (Oracle 12.2 and later), the root must not use the
-- global port. Run this only on your own installation or if your instructor asks:
-- EXEC DBMS_XDB_CONFIG.SETGLOBALPORTENABLED(FALSE);

ALTER SESSION SET CONTAINER = &pdb_name;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(&em_port);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS https_port FROM dual;

-- EM Express is not available in every Oracle version (it was removed in Oracle 23ai).
-- If it is missing, use SQL Developer (View > DBA) and show the same information.
