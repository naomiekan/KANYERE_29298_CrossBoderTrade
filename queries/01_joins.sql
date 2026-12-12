-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 01: JOINS. Run as NAOMIE_ADMIN inside the PDB after the data is loaded.
SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

PROMPT === J1. INNER JOIN of five tables: the 10 largest chapters imported from China in 2025
SELECT p.partner_name, ir.period_year, ir.chapter_code,
       SUBSTR(d.description, 1, 50) AS description, ir.cif_value_usd
FROM   import_record ir
JOIN   partner p                ON p.partner_code = ir.partner_code
JOIN   reporting_period rp      ON rp.period_year = ir.period_year
JOIN   hs_chapter_description d ON d.classification_code = rp.classification_code
                               AND d.chapter_code = ir.chapter_code
WHERE  p.partner_name = 'China'
AND    ir.period_year = 2025
ORDER  BY ir.cif_value_usd DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT === J2. LEFT JOIN: how many HS chapters had NO import from Tanzania in 2024
SELECT COUNT(*) AS chapters_without_imports
FROM   hs_chapter c
LEFT JOIN import_record ir
       ON  ir.chapter_code = c.chapter_code
       AND ir.period_year  = 2024
       AND ir.partner_code = (SELECT partner_code FROM partner WHERE partner_name = 'United Rep. of Tanzania')
WHERE  ir.import_id IS NULL;

PROMPT === J3. JOIN with the estimation flag: records with an estimated net weight, with the flag meaning
SELECT ef.flag_code, ef.flag_meaning, COUNT(*) AS records
FROM   import_record ir
JOIN   estimation_flag ef ON ef.flag_code = ir.estimation_flag
GROUP  BY ef.flag_code, ef.flag_meaning
ORDER  BY ef.flag_code;

PROMPT === J4. Join across the period and classification: HS version used each year and its number of records
SELECT rp.period_year, rp.classification_code, c.description AS hs_revision, COUNT(*) AS records
FROM   reporting_period rp
JOIN   classification c ON c.classification_code = rp.classification_code
JOIN   import_record ir ON ir.period_year = rp.period_year
GROUP  BY rp.period_year, rp.classification_code, c.description
ORDER  BY rp.period_year;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
