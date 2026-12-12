-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 02: GROUP BY, HAVING and aggregate functions.
SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

PROMPT === G1. Total imports per year from the 7 partner countries (the world total is excluded)
SELECT ir.period_year, COUNT(*) AS records, SUM(ir.cif_value_usd) AS total_cif_usd
FROM   import_record ir
JOIN   partner p ON p.partner_code = ir.partner_code
WHERE  p.is_aggregate = 'N'
GROUP  BY ir.period_year
ORDER  BY ir.period_year;

PROMPT === G2. Five largest chapters in 2025 according to the world total
SELECT ir.chapter_code, SUBSTR(d.description, 1, 50) AS description, SUM(ir.cif_value_usd) AS world_cif_usd
FROM   import_record ir
JOIN   partner p                ON p.partner_code = ir.partner_code
JOIN   reporting_period rp      ON rp.period_year = ir.period_year
JOIN   hs_chapter_description d ON d.classification_code = rp.classification_code
                               AND d.chapter_code = ir.chapter_code
WHERE  p.is_aggregate = 'Y'
AND    ir.period_year = 2025
GROUP  BY ir.chapter_code, d.description
ORDER  BY world_cif_usd DESC
FETCH FIRST 5 ROWS ONLY;

PROMPT === G3. HAVING: partners that supplied more than 50 different chapters in 2025
SELECT p.partner_name, COUNT(*) AS chapters_supplied, ROUND(AVG(ir.cif_value_usd), 2) AS average_value_usd
FROM   import_record ir
JOIN   partner p ON p.partner_code = ir.partner_code
WHERE  ir.period_year = 2025
AND    p.is_aggregate = 'N'
GROUP  BY p.partner_name
HAVING COUNT(*) > 50
ORDER  BY chapters_supplied DESC;

PROMPT === G4. Records with an estimated net weight per year (conditional count)
SELECT ir.period_year,
       COUNT(*) AS total_records,
       SUM(CASE WHEN ef.is_estimated = 'Y' THEN 1 ELSE 0 END) AS estimated_records
FROM   import_record ir
JOIN   estimation_flag ef ON ef.flag_code = ir.estimation_flag
GROUP  BY ir.period_year
ORDER  BY ir.period_year;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
