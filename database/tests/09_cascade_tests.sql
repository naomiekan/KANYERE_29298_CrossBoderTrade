-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 09: referential action tests (delete rules). Run as NAOMIE_ADMIN inside the PDB.
-- Nothing is kept: ROLLBACK at the end.
--
-- How key updates are handled in Oracle (ON UPDATE CASCADE does not exist):
-- Primary key values are never updated, because codes such as partner_code or chapter_code
-- identify real-world entities and do not change. If a code ever had to change, the safe way is
-- to insert a new parent row with the new key, update the child rows to point to it, and then
-- delete the old parent row, all in one transaction. A deferrable foreign key or a surrogate key
-- (like import_id) can also be used to avoid cascading key changes.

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
INSERT INTO hs_chapter (chapter_code) VALUES ('99');
INSERT INTO hs_chapter_description (classification_code, chapter_code, description) VALUES ('T9', '99', 'Test description for chapter 99');
INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd, estimation_flag) VALUES (2099, 99999, '98', 100, 9);

PROMPT === A. ON DELETE SET NULL: delete the estimation flag, the import record stays with a NULL flag
SELECT import_id, partner_code, chapter_code, estimation_flag FROM import_record WHERE partner_code = 99999;
DELETE FROM estimation_flag WHERE flag_code = 9;
SELECT import_id, partner_code, chapter_code, estimation_flag FROM import_record WHERE partner_code = 99999;

PROMPT === B. ON DELETE CASCADE: delete chapter 99, its description is deleted too
SELECT classification_code, chapter_code, description FROM hs_chapter_description WHERE chapter_code = '99';
DELETE FROM hs_chapter WHERE chapter_code = '99';
SELECT COUNT(*) AS descriptions_left_for_99 FROM hs_chapter_description WHERE chapter_code = '99';

PROMPT === C. NO ACTION: delete a partner that has import records. EXPECTED ERROR ORA-02292 (FK_IMPORT_RECORD_PARTNER)
DELETE FROM partner WHERE partner_code = 99999;

PROMPT === D. NO ACTION: delete a chapter used by import records. EXPECTED ERROR ORA-02292 (FK_IMPORT_RECORD_HS_CHAPTER)
DELETE FROM hs_chapter WHERE chapter_code = '98';

PROMPT === E. NO ACTION: delete a reporting period used by import records. EXPECTED ERROR ORA-02292
DELETE FROM reporting_period WHERE period_year = 2099;

PROMPT === F. NO ACTION: delete a classification used by a period. EXPECTED ERROR ORA-02292 (FK_REPORTING_PERIOD_CLASSIFICATION)
DELETE FROM classification WHERE classification_code = 'T9';

PROMPT === Cleanup: nothing is kept
ROLLBACK;
SELECT COUNT(*) AS test_rows_left FROM classification WHERE classification_code = 'T9';
