-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Analytics 02: LAG()
-- Business question: by how much did the imports from each partner grow or fall compared with the previous year?
-- Decision supported: spot a supplier whose imports fall sharply (risk) or rise quickly (dependency).
SET LINESIZE 220
SET PAGESIZE 60
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A50

SELECT partner_name,
       period_year,
       total_cif_usd,
       LAG(total_cif_usd) OVER (PARTITION BY partner_name ORDER BY period_year) AS previous_year_usd,
       ROUND((total_cif_usd - LAG(total_cif_usd) OVER (PARTITION BY partner_name ORDER BY period_year))
             / NULLIF(LAG(total_cif_usd) OVER (PARTITION BY partner_name ORDER BY period_year), 0) * 100, 2) AS growth_pct
FROM   vw_partner_year_total
ORDER  BY partner_name, period_year;
