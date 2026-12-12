-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Security script 02 (Phase VII): the few extra rights the innovation app needs. Run as NAOMIE_ADMIN inside the PDB.
-- The app never receives rights to change data directly: it calls the PL/SQL procedures, so the weekday and
-- holiday triggers and the audit log stay in charge.

SET SQLBLANKLINES ON

GRANT SELECT ON vw_import_report TO role_employee;
GRANT SELECT ON vw_partner_year_total TO role_employee;
GRANT EXECUTE ON fn_check_restriction TO role_employee;
GRANT EXECUTE ON fn_is_test_mode TO role_employee;
GRANT EXECUTE ON fn_check_restriction TO role_analyst;
GRANT EXECUTE ON fn_is_test_mode TO role_analyst;
GRANT EXECUTE ON fn_check_restriction TO role_auditor;
GRANT EXECUTE ON fn_is_test_mode TO role_auditor;
GRANT SELECT ON vw_partner_year_total TO role_auditor;
GRANT SELECT ON vw_import_report TO role_auditor;

COLUMN grantee FORMAT A16
COLUMN table_name FORMAT A28
COLUMN privilege FORMAT A10
SELECT grantee, table_name, privilege FROM dba_tab_privs
WHERE  grantee IN ('ROLE_EMPLOYEE', 'ROLE_ANALYST', 'ROLE_AUDITOR') ORDER BY grantee, table_name, privilege;
