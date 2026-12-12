-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 08: constraint tests. Each statement marked "EXPECTED ERROR" must be rejected by Oracle.
-- Run as NAOMIE_ADMIN inside the PDB, after scripts 01 to 04. Nothing is kept: ROLLBACK at the end.

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32

SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

-- Test rows with codes that do not exist in the real data (rolled back at the end).
INSERT INTO classification (classification_code, description) VALUES ('T9', 'Test version');
INSERT INTO reporting_period (period_year, period_start_date, classification_code) VALUES (2099, DATE '2099-01-01', 'T9');
INSERT INTO partner (partner_code, partner_iso, partner_name) VALUES (99999, 'ZZZ', 'Test Partner');
INSERT INTO hs_chapter (chapter_code) VALUES ('98');
INSERT INTO estimation_flag (flag_code, is_estimated, flag_meaning) VALUES (9, 'Y', 'Test flag');

PROMPT === 1. PRIMARY KEY: duplicate key. EXPECTED ERROR ORA-00001 (PK_CLASSIFICATION)
INSERT INTO classification (classification_code, description) VALUES ('T9', 'Duplicate');

PROMPT === 2. UNIQUE: second partner with the same ISO code. EXPECTED ERROR ORA-00001 (UQ_PARTNER_PARTNER_ISO)
INSERT INTO partner (partner_code, partner_iso, partner_name) VALUES (99998, 'ZZZ', 'Another Partner');

PROMPT === 3. UNIQUE (composite): the same year, partner and chapter twice. EXPECTED ERROR on the second row
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2099, 99999, '98', 100);
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2099, 99999, '98', 200);

PROMPT === 4. NOT NULL: partner without a name. EXPECTED ERROR ORA-01400
INSERT INTO partner (partner_code, partner_iso, partner_name) VALUES (99997, 'YYY', NULL);

PROMPT === 5. CHECK: is_aggregate must be Y or N. EXPECTED ERROR ORA-02290 (CK_PARTNER_IS_AGGREGATE)
INSERT INTO partner (partner_code, partner_iso, partner_name, is_aggregate) VALUES (99996, 'XXX', 'Bad Flag', 'X');

PROMPT === 6. CHECK: a negative import value. EXPECTED ERROR ORA-02290 (CK_IMPORT_RECORD_CIF_VALUE_USD)
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2099, 99999, '98', -5);

PROMPT === 7. CHECK on UPDATE: start date must belong to the year. EXPECTED ERROR ORA-02290 (CK_REPORTING_PERIOD_START_DATE)
UPDATE reporting_period SET period_start_date = DATE '2098-01-01' WHERE period_year = 2099;

PROMPT === 8. CHECK: chapter code must be two digits. EXPECTED ERROR ORA-02290 (CK_HS_CHAPTER_CHAPTER_CODE)
INSERT INTO hs_chapter (chapter_code) VALUES ('A1');

PROMPT === 9. FOREIGN KEY: a record whose partner does not exist. EXPECTED ERROR ORA-02291 (FK_IMPORT_RECORD_PARTNER)
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2099, 77777, '98', 100);

PROMPT === 10. DEFAULT values: is_aggregate, import_id (sequence) and loaded_at are filled automatically
INSERT INTO partner (partner_code, partner_iso, partner_name) VALUES (99995, 'WWW', 'Default Test');
SELECT partner_code, partner_name, is_aggregate FROM partner WHERE partner_code = 99995;
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2099, 99995, '98', 50);
SELECT import_id, partner_code, cif_value_usd, loaded_at FROM import_record WHERE partner_code = 99995;

PROMPT === 11. VIEW WITH CHECK OPTION: a world total inserted through the country view. EXPECTED ERROR ORA-01402
INSERT INTO vw_country_partner (partner_code, partner_iso, partner_name, is_aggregate) VALUES (99994, 'VVV', 'Fake World', 'Y');

PROMPT === 12. VIEW WITH READ ONLY: change a value through the read-only view. EXPECTED ERROR ORA-42399
DELETE FROM vw_world_total_by_chapter;

PROMPT === Cleanup: nothing is kept
ROLLBACK;
SELECT COUNT(*) AS test_rows_left FROM classification WHERE classification_code = 'T9';
