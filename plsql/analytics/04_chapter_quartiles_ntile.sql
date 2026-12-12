-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Analytics 04: NTILE()
-- Business question: into which quarter (quartile) of the 2025 world imports does each chapter fall?
-- Decision supported: treat quartile 1 chapters as strategic, and review quartile 4 chapters less often.
SET LINESIZE 220
SET PAGESIZE 60
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A50

WITH world AS (
  SELECT ir.chapter_code, ir.cif_value_usd AS value_usd
  FROM   import_record ir
  JOIN   partner p ON p.partner_code = ir.partner_code
  WHERE  p.is_aggregate = 'Y'
  AND    ir.period_year = 2025
)
SELECT NTILE(4) OVER (ORDER BY value_usd DESC) AS quartile,
       chapter_code,
       SUBSTR(fn_get_chapter_description(chapter_code, 2025), 1, 50) AS description,
       value_usd
FROM   world
ORDER  BY quartile, value_usd DESC;
