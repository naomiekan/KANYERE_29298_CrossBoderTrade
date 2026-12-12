-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Compile check (design question 7): every object must be VALID and USER_ERRORS must be empty.
-- Run as NAOMIE_ADMIN inside the PDB, after scripts 01 to 10.

SET LINESIZE 200
SET PAGESIZE 60
COLUMN object_name FORMAT A34

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
ORDER  BY object_type, object_name;

SELECT COUNT(*) AS invalid_objects
FROM   user_objects
WHERE  object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
AND    status <> 'VALID';

SELECT name, type, line, text FROM user_errors ORDER BY name, type, sequence;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
