-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 05: execution plan of one query before and after adding an index (Task 5).
-- Run as NAOMIE_ADMIN inside the PDB after the data is loaded.
-- Query: the import records above a high value, largest first.

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

-- Make sure the optimizer has statistics, and make sure the index does not exist yet.
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_import_record_cif_value';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -1418 THEN RAISE; END IF;
END;
/
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'IMPORT_RECORD')

PROMPT === How selective is the condition? (few rows out of 3375 means an index is useful)
SELECT COUNT(*) AS rows_above_threshold, (SELECT COUNT(*) FROM import_record) AS total_rows
FROM   import_record WHERE cif_value_usd > 500000000;

PROMPT === Plan BEFORE the index
EXPLAIN PLAN FOR
SELECT import_id, period_year, partner_code, chapter_code, cif_value_usd
FROM   import_record
WHERE  cif_value_usd > 500000000
ORDER  BY cif_value_usd DESC;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, NULL, 'BASIC +COST'));

-- Index justification: the value column is used in WHERE and ORDER BY of ranking reports.
CREATE INDEX idx_import_record_cif_value ON import_record (cif_value_usd) TABLESPACE importcost_idx;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'IMPORT_RECORD')

PROMPT === Plan AFTER the index
EXPLAIN PLAN FOR
SELECT import_id, period_year, partner_code, chapter_code, cif_value_usd
FROM   import_record
WHERE  cif_value_usd > 500000000
ORDER  BY cif_value_usd DESC;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, NULL, 'BASIC +COST'));

-- Expected: TABLE ACCESS FULL (and a SORT) before the index; INDEX RANGE SCAN DESCENDING after it.
-- If the plan does not change, the condition is not selective enough: raise the threshold above.
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
