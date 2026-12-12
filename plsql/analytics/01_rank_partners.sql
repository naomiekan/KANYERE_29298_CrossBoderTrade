-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Analytics 01: RANK()
-- Business question: which partner countries supply the most to Rwanda each year, and does the ranking change?
-- Decision supported: which suppliers deserve long-term contracts and which ones are losing weight.
SET LINESIZE 220
SET PAGESIZE 60
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A50

SELECT period_year,
       partner_name,
       total_cif_usd,
       RANK() OVER (PARTITION BY period_year ORDER BY total_cif_usd DESC) AS rank_in_year
FROM   vw_partner_year_total
ORDER  BY period_year, rank_in_year;
