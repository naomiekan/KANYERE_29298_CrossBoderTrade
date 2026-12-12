-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 10: validation and testing (Task 10). Run as NAOMIE_ADMIN inside the PDB, after scripts 01 to 09.
-- It only reads data. The output is spooled to 10_validation_output.txt in the current folder.

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SPOOL 10_validation_output.txt
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

PROMPT === 1. Row counts: staging against final tables
-- The fact table must have exactly as many rows as the cleaned staging table.
-- The reference tables hold each value once, so they have FEWER rows than staging by design:
-- the expected number is the number of distinct values found in staging.
SELECT 'stg_import_raw (loaded CSV)' AS source, COUNT(*) AS row_count FROM stg_import_raw
UNION ALL SELECT 'stg_import_clean (after cleaning)', COUNT(*) FROM stg_import_clean
UNION ALL SELECT 'import_record (final table)', COUNT(*) FROM import_record;

SELECT 'CLASSIFICATION' AS table_name,
       (SELECT COUNT(DISTINCT classification_code) FROM stg_import_clean) AS expected_distinct,
       (SELECT COUNT(*) FROM classification) AS rows_in_table FROM dual
UNION ALL SELECT 'ESTIMATION_FLAG', (SELECT COUNT(DISTINCT estimation_flag) FROM stg_import_clean), (SELECT COUNT(*) FROM estimation_flag) FROM dual
UNION ALL SELECT 'PARTNER', (SELECT COUNT(DISTINCT partner_code_n) FROM stg_import_clean), (SELECT COUNT(*) FROM partner) FROM dual
UNION ALL SELECT 'HS_CHAPTER', (SELECT COUNT(DISTINCT cmd_code) FROM stg_import_clean), (SELECT COUNT(*) FROM hs_chapter) FROM dual
UNION ALL SELECT 'REPORTING_PERIOD', (SELECT COUNT(DISTINCT period_year) FROM stg_import_clean), (SELECT COUNT(*) FROM reporting_period) FROM dual
UNION ALL SELECT 'HS_CHAPTER_DESCRIPTION', (SELECT COUNT(DISTINCT classification_code || '-' || cmd_code) FROM stg_import_clean), (SELECT COUNT(*) FROM hs_chapter_description) FROM dual
UNION ALL SELECT 'IMPORT_RECORD', (SELECT COUNT(*) FROM stg_import_clean), (SELECT COUNT(*) FROM import_record) FROM dual;

PROMPT === 2. Same total value in staging and in the final table
SELECT (SELECT SUM(cif_value_usd) FROM stg_import_clean) AS staging_total_usd,
       (SELECT SUM(cif_value_usd) FROM import_record)    AS table_total_usd
FROM   dual;

PROMPT === 3. No orphan rows: every child row has its parent (all counts must be 0)
SELECT 'reporting_period -> classification' AS check_name, COUNT(*) AS orphan_rows
FROM reporting_period c WHERE NOT EXISTS (SELECT 1 FROM classification p WHERE p.classification_code = c.classification_code)
UNION ALL
SELECT 'hs_chapter_description -> classification', COUNT(*)
FROM hs_chapter_description c WHERE NOT EXISTS (SELECT 1 FROM classification p WHERE p.classification_code = c.classification_code)
UNION ALL
SELECT 'hs_chapter_description -> hs_chapter', COUNT(*)
FROM hs_chapter_description c WHERE NOT EXISTS (SELECT 1 FROM hs_chapter p WHERE p.chapter_code = c.chapter_code)
UNION ALL
SELECT 'import_record -> reporting_period', COUNT(*)
FROM import_record c WHERE NOT EXISTS (SELECT 1 FROM reporting_period p WHERE p.period_year = c.period_year)
UNION ALL
SELECT 'import_record -> partner', COUNT(*)
FROM import_record c WHERE NOT EXISTS (SELECT 1 FROM partner p WHERE p.partner_code = c.partner_code)
UNION ALL
SELECT 'import_record -> hs_chapter', COUNT(*)
FROM import_record c WHERE NOT EXISTS (SELECT 1 FROM hs_chapter p WHERE p.chapter_code = c.chapter_code)
UNION ALL
SELECT 'import_record -> estimation_flag', COUNT(*)
FROM import_record c WHERE c.estimation_flag IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM estimation_flag p WHERE p.flag_code = c.estimation_flag);

PROMPT === 4. Every import record has a chapter description (the report view joins six tables)
SELECT (SELECT COUNT(*) FROM import_record) AS import_records,
       (SELECT COUNT(*) FROM vw_import_report) AS rows_in_report_view
FROM   dual;

PROMPT === 5. Constraints: all must be ENABLED and VALIDATED
COLUMN constraint_type FORMAT A5
SELECT constraint_type, status, validated, COUNT(*) AS constraint_count
FROM   user_constraints
WHERE  table_name IN ('CLASSIFICATION','REPORTING_PERIOD','PARTNER','HS_CHAPTER','HS_CHAPTER_DESCRIPTION','ESTIMATION_FLAG','IMPORT_RECORD')
GROUP  BY constraint_type, status, validated
ORDER  BY constraint_type;

PROMPT --- Constraints that are NOT enabled or NOT validated (expected: no rows selected)
SELECT constraint_name, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('CLASSIFICATION','REPORTING_PERIOD','PARTNER','HS_CHAPTER','HS_CHAPTER_DESCRIPTION','ESTIMATION_FLAG','IMPORT_RECORD')
  AND  (status <> 'ENABLED' OR validated <> 'VALIDATED');

PROMPT --- Constraints with a system-generated name (expected: 0)
SELECT COUNT(*) AS system_named_constraints
FROM   user_constraints
WHERE  constraint_name LIKE 'SYS\_C%' ESCAPE '\';

PROMPT === 6. Data sanity checks (expected: 0 rows or 0)
SELECT COUNT(*) AS negative_values FROM import_record WHERE cif_value_usd < 0;
SELECT COUNT(*) AS records_without_flag FROM import_record WHERE estimation_flag IS NULL;
SELECT COUNT(*) AS chapter_codes_not_two_digits FROM hs_chapter WHERE NOT REGEXP_LIKE(chapter_code, '^[0-9]{2}$');
SELECT COUNT(*) AS rows_per_year_partner_chapter_duplicates
FROM  (SELECT period_year, partner_code, chapter_code FROM import_record
       GROUP BY period_year, partner_code, chapter_code HAVING COUNT(*) > 1);

SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
SPOOL OFF
