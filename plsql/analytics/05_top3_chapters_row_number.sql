-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Analytics 05: ROW_NUMBER()
-- Business question: which three product chapters does each partner country supply the most in 2025?
-- Decision supported: know what each supplier is relied on for, and where to look for alternatives.
SET LINESIZE 220
SET PAGESIZE 60
COLUMN partner_name FORMAT A26
COLUMN description FORMAT A50

SELECT partner_name, chapter_code, SUBSTR(chapter_description, 1, 50) AS description, cif_value_usd, rank_in_partner
FROM  (SELECT partner_name, chapter_code, chapter_description, cif_value_usd,
              ROW_NUMBER() OVER (PARTITION BY partner_name ORDER BY cif_value_usd DESC) AS rank_in_partner
       FROM   vw_import_report
       WHERE  period_year = 2025
       AND    is_aggregate = 'N')
WHERE  rank_in_partner <= 3
ORDER  BY partner_name, rank_in_partner;
