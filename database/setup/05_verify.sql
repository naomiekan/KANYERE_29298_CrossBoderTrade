-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 05: verification queries (Task 6). Run the first part as SYSDBA in the root,
-- then the second part as the PDB admin user.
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

SPOOL 05_verify_output.txt

PROMPT === 1. The PDB exists and is open (run in the root container) ===
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT con_id, name, open_mode FROM v$pdbs WHERE name = UPPER('&pdb_name');

PROMPT === 4. Archive log mode of the database ===
SELECT name, log_mode FROM v$database;

CONNECT &admin_user/"&first_name"@//&db_host:&db_port/&pdb_name
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === 2. Admin user default and temporary tablespaces ===
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = UPPER('&admin_user');

PROMPT === 3. Tablespaces: size, autoextend and maximum size ===
COLUMN tablespace_name FORMAT A22
COLUMN file_name       FORMAT A60
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS size_mb,
       autoextensible, ROUND(maxbytes/1024/1024) AS max_mb,
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter WHERE name = 'db_block_size') / 1024 / 1024) AS next_mb
FROM   dba_data_files
WHERE  tablespace_name LIKE UPPER('&project._%')
UNION ALL
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024),
       autoextensible, ROUND(maxbytes/1024/1024),
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter WHERE name = 'db_block_size') / 1024 / 1024)
FROM   dba_temp_files
WHERE  tablespace_name LIKE UPPER('&project._%');

SPOOL OFF
