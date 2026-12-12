-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 07: insert the cleaned data into the final tables, parent tables first, then child tables.
-- Run as NAOMIE_ADMIN inside the PDB, after script 06. Safe to run once; to run again, empty the tables first
-- (DELETE in the reverse order: import_record, hs_chapter_description, reporting_period, hs_chapter, partner,
-- estimation_flag, classification).

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60

-- 1. CLASSIFICATION (parent). H4 and H6 are the UN Comtrade codes for the HS 2012 and HS 2022 revisions.
INSERT INTO classification (classification_code, description)
SELECT DISTINCT classification_code,
       CASE classification_code WHEN 'H4' THEN 'HS 2012' WHEN 'H6' THEN 'HS 2022' END
FROM   stg_import_clean;

-- 2. ESTIMATION_FLAG (parent)
INSERT INTO estimation_flag (flag_code, is_estimated, flag_meaning)
SELECT DISTINCT estimation_flag, is_estimated,
       CASE estimation_flag WHEN 0 THEN 'No estimation' WHEN 4 THEN 'Net weight estimated' END
FROM   stg_import_clean;

-- 3. PARTNER (parent)
INSERT INTO partner (partner_code, partner_iso, partner_name, is_aggregate)
SELECT DISTINCT partner_code_n, partner_iso, partner_desc, is_aggregate
FROM   stg_import_clean;

-- 4. HS_CHAPTER (parent)
INSERT INTO hs_chapter (chapter_code)
SELECT DISTINCT cmd_code FROM stg_import_clean;

-- 5. REPORTING_PERIOD (needs CLASSIFICATION)
INSERT INTO reporting_period (period_year, period_start_date, classification_code)
SELECT DISTINCT period_year, period_start_date, classification_code
FROM   stg_import_clean;

-- 6. HS_CHAPTER_DESCRIPTION (needs CLASSIFICATION and HS_CHAPTER)
INSERT INTO hs_chapter_description (classification_code, chapter_code, description)
SELECT DISTINCT classification_code, cmd_code, cmd_desc
FROM   stg_import_clean;

-- 7. IMPORT_RECORD (child of PERIOD, PARTNER, CHAPTER and FLAG)
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd, estimation_flag)
SELECT period_year, partner_code_n, cmd_code, cif_value_usd, estimation_flag
FROM   stg_import_clean;

COMMIT;

-- Evidence: rows in each table (expected 2, 2, 8, 95, 5, 190 and 3375)
SELECT 'CLASSIFICATION' AS table_name, COUNT(*) AS rows_loaded FROM classification
UNION ALL SELECT 'ESTIMATION_FLAG', COUNT(*) FROM estimation_flag
UNION ALL SELECT 'PARTNER', COUNT(*) FROM partner
UNION ALL SELECT 'HS_CHAPTER', COUNT(*) FROM hs_chapter
UNION ALL SELECT 'REPORTING_PERIOD', COUNT(*) FROM reporting_period
UNION ALL SELECT 'HS_CHAPTER_DESCRIPTION', COUNT(*) FROM hs_chapter_description
UNION ALL SELECT 'IMPORT_RECORD', COUNT(*) FROM import_record;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
