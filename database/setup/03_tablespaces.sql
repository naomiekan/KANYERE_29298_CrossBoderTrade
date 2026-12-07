-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 03: create the tablespaces and set the admin user's defaults and quotas.
-- Run as the PDB admin user (or SYSDBA after ALTER SESSION SET CONTAINER).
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

-- Make sure we are inside the PDB.
SHOW CON_NAME;

-- If your PDB uses Oracle Managed Files, delete the file names and keep only SIZE...
CREATE TABLESPACE &project._data
  DATAFILE '&pdb_dir.&project._data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE &project._idx
  DATAFILE '&pdb_dir.&project._idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE &project._temp
  TEMPFILE '&pdb_dir.&project._temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Defaults and quotas for the admin user.
ALTER USER &admin_user DEFAULT TABLESPACE &project._data;
ALTER USER &admin_user TEMPORARY TABLESPACE &project._temp;
ALTER USER &admin_user QUOTA UNLIMITED ON &project._data;
ALTER USER &admin_user QUOTA UNLIMITED ON &project._idx;
