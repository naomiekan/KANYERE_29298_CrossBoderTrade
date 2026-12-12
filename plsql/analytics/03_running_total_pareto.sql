-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Analytics 03: running total with SUM() OVER
-- Business question: how many product chapters make up the first 80 percent of the world imports of 2025?
-- Decision supported: concentrate market monitoring and sourcing effort on the few chapters that matter most.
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
SELECT chapter_code,
       value_usd,
       SUM(value_usd) OVER (ORDER BY value_usd DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_usd,
       ROUND(SUM(value_usd) OVER (ORDER BY value_usd DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(value_usd) OVER () * 100, 1) AS cumulative_share_pct
FROM   world
ORDER  BY value_usd DESC;
