-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 04: query each view and show the results.
SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

PROMPT === V1. vw_import_report (reporting view, joins six tables)
SELECT period_year, partner_name, chapter_code, SUBSTR(chapter_description, 1, 40) AS description, cif_value_usd, is_estimated
FROM   vw_import_report
WHERE  partner_name = 'Kenya' AND period_year = 2024
ORDER  BY cif_value_usd DESC
FETCH FIRST 10 ROWS ONLY;
SELECT COUNT(*) AS rows_in_vw_import_report FROM vw_import_report;

PROMPT === V2. vw_partner_year_total (summary view with GROUP BY)
SELECT * FROM vw_partner_year_total ORDER BY period_year, total_cif_usd DESC FETCH FIRST 15 ROWS ONLY;

PROMPT === V3. vw_world_total_by_chapter (read-only view)
SELECT * FROM vw_world_total_by_chapter WHERE period_year = 2025 ORDER BY world_cif_usd DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === V4. vw_country_partner (view WITH CHECK OPTION: countries only)
SELECT * FROM vw_country_partner ORDER BY partner_name;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
