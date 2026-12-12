-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Security script (Phase VI): roles, users and least-privilege grants. Run as NAOMIE_ADMIN inside the PDB,
-- after all objects exist. Lab-only passwords: never use weak passwords on a real system.
--
-- Who can do what:
--   NAOMIE_ADMIN  : owner and DBA. Owns all objects; the weekday/holiday rule also applies to this user.
--   EMP_CLERK     : employee (ROLE_EMPLOYEE). Reads reference data, writes IMPORT_RECORD and PARTNER and runs the
--                   data procedures. Cannot touch AUDIT_LOG, HOLIDAYS, RULE_CLOCK or the test-date procedures.
--   EMP_ANALYST   : read-only (ROLE_ANALYST). Reads the four reporting views only. Cannot insert, update or delete.
--   AUD_REVIEWER  : auditor (ROLE_AUDITOR). Reads AUDIT_LOG and its summary view only.
-- All code runs with the rights of its owner (definer rights), so employees never need direct access to the
-- audit and rule tables, and the audit rows are written even when the employee has no right on AUDIT_LOG.

SET SQLBLANKLINES ON
ACCEPT clerk_pwd CHAR PROMPT 'Password of EMP_CLERK: ' HIDE
ACCEPT analyst_pwd CHAR PROMPT 'Password of EMP_ANALYST: ' HIDE
ACCEPT auditor_pwd CHAR PROMPT 'Password of AUD_REVIEWER: ' HIDE
SET DEFINE ON

CREATE ROLE role_employee;
CREATE ROLE role_analyst;
CREATE ROLE role_auditor;

-- Employees: DML only on the tables they need, nothing on delete of partners.
GRANT SELECT, INSERT, UPDATE, DELETE ON import_record TO role_employee;
GRANT SELECT, INSERT, UPDATE ON partner TO role_employee;
GRANT SELECT ON hs_chapter TO role_employee;
GRANT SELECT ON hs_chapter_description TO role_employee;
GRANT SELECT ON reporting_period TO role_employee;
GRANT SELECT ON classification TO role_employee;
GRANT SELECT ON estimation_flag TO role_employee;
GRANT SELECT ON vw_upcoming_holidays TO role_employee;
GRANT EXECUTE ON prc_add_partner TO role_employee;
GRANT EXECUTE ON prc_add_import_record TO role_employee;
GRANT EXECUTE ON prc_update_import_value TO role_employee;
GRANT EXECUTE ON prc_remove_import_record TO role_employee;
GRANT EXECUTE ON fn_get_partner_total TO role_employee;
GRANT EXECUTE ON fn_get_world_share TO role_employee;
GRANT EXECUTE ON pkg_import_admin TO role_employee;
GRANT EXECUTE ON pkg_secure_search TO role_employee;

-- Analysts: reporting views only.
GRANT SELECT ON vw_import_report TO role_analyst;
GRANT SELECT ON vw_partner_year_total TO role_analyst;
GRANT SELECT ON vw_world_total_by_chapter TO role_analyst;
GRANT SELECT ON vw_country_partner TO role_analyst;
GRANT EXECUTE ON pkg_secure_search TO role_analyst;

-- Auditors: audit data only.
GRANT SELECT ON audit_log TO role_auditor;
GRANT SELECT ON vw_audit_summary TO role_auditor;

CREATE USER emp_clerk IDENTIFIED BY "&clerk_pwd" DEFAULT TABLESPACE importcost_data TEMPORARY TABLESPACE importcost_temp;
CREATE USER emp_analyst IDENTIFIED BY "&analyst_pwd" DEFAULT TABLESPACE importcost_data TEMPORARY TABLESPACE importcost_temp;
CREATE USER aud_reviewer IDENTIFIED BY "&auditor_pwd" DEFAULT TABLESPACE importcost_data TEMPORARY TABLESPACE importcost_temp;
GRANT CREATE SESSION TO emp_clerk, emp_analyst, aud_reviewer;
GRANT role_employee TO emp_clerk;
GRANT role_analyst  TO emp_analyst;
GRANT role_auditor  TO aud_reviewer;

-- Evidence: users, roles and object privileges
COLUMN grantee FORMAT A16
COLUMN granted_role FORMAT A16
COLUMN table_name FORMAT A28
COLUMN privilege FORMAT A10
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee IN ('EMP_CLERK', 'EMP_ANALYST', 'AUD_REVIEWER') ORDER BY grantee;
SELECT grantee, table_name, privilege FROM dba_tab_privs
WHERE  grantee IN ('ROLE_EMPLOYEE', 'ROLE_ANALYST', 'ROLE_AUDITOR') ORDER BY grantee, table_name, privilege;
