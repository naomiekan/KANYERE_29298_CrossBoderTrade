-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 03: SUBQUERIES (scalar, IN, EXISTS and correlated).
SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
COLUMN pdb FORMAT A32
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A52
COLUMN chapter_description FORMAT A52
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

PROMPT === S1. Scalar subquery: chapters imported from China in 2025 above China's average chapter value
SELECT ir.chapter_code, ir.cif_value_usd
FROM   import_record ir
JOIN   partner p ON p.partner_code = ir.partner_code
WHERE  p.partner_name = 'China'
AND    ir.period_year = 2025
AND    ir.cif_value_usd > (SELECT AVG(i2.cif_value_usd)
                           FROM   import_record i2
                           JOIN   partner p2 ON p2.partner_code = i2.partner_code
                           WHERE  p2.partner_name = 'China' AND i2.period_year = 2025)
ORDER  BY ir.cif_value_usd DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT === S2. Subquery on a view: partners whose 2025 total is above the average partner total
SELECT partner_name, total_cif_usd
FROM   vw_partner_year_total
WHERE  period_year = 2025
AND    total_cif_usd > (SELECT AVG(total_cif_usd) FROM vw_partner_year_total WHERE period_year = 2025)
ORDER  BY total_cif_usd DESC;

PROMPT === S3. IN subquery: chapters where the world total of 2025 is above 100 million USD
SELECT c.chapter_code, SUBSTR(d.description, 1, 50) AS description
FROM   hs_chapter c
JOIN   hs_chapter_description d ON d.chapter_code = c.chapter_code AND d.classification_code = 'H6'
WHERE  c.chapter_code IN (SELECT ir.chapter_code
                          FROM   import_record ir
                          JOIN   partner p ON p.partner_code = ir.partner_code
                          WHERE  p.is_aggregate = 'Y'
                          AND    ir.period_year = 2025
                          AND    ir.cif_value_usd > 100000000)
ORDER  BY c.chapter_code;

PROMPT === S4. NOT EXISTS: partners with no record in 2021 (shows partners added later, if any)
SELECT p.partner_name
FROM   partner p
WHERE  NOT EXISTS (SELECT 1 FROM import_record ir
                   WHERE  ir.partner_code = p.partner_code AND ir.period_year = 2021);

PROMPT === S5. Correlated subquery: the largest partner (by total) of each year
SELECT t.period_year, t.partner_name, t.total_cif_usd
FROM   vw_partner_year_total t
WHERE  t.total_cif_usd = (SELECT MAX(t2.total_cif_usd) FROM vw_partner_year_total t2 WHERE t2.period_year = t.period_year)
ORDER  BY t.period_year;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
