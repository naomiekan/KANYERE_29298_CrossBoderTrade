-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Test script 14: access control and SQL injection (Phase VI). Run in SQL*Plus after script 13.

SET SQLBLANKLINES ON
SET DEFINE ON
SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 60
ACCEPT admin_pwd CHAR PROMPT 'Password of the admin user (lab convention, not stored): ' HIDE
ACCEPT clerk_pwd CHAR PROMPT 'Password of EMP_CLERK: ' HIDE
ACCEPT analyst_pwd CHAR PROMPT 'Password of EMP_ANALYST: ' HIDE
ACCEPT auditor_pwd CHAR PROMPT 'Password of AUD_REVIEWER: ' HIDE


CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_set_test_date(DATE '2026-12-19')
PROMPT === A1. EMPLOYEE (EMP_CLERK) without the right: delete a partner, read the audit log, change the test date
CONNECT emp_clerk/"&clerk_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
DELETE FROM naomie_admin.partner WHERE partner_code = -1;
SELECT * FROM naomie_admin.audit_log;
EXEC naomie_admin.prc_set_test_date(DATE '2026-12-19')
PROMPT === A2. ANALYST (EMP_ANALYST): can read a view, cannot insert
CONNECT emp_analyst/"&analyst_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
SELECT COUNT(*) AS rows_in_report_view FROM naomie_admin.vw_import_report;
INSERT INTO naomie_admin.partner (partner_code, partner_iso, partner_name) VALUES (99102, 'ANA', 'Analyst Test');
INSERT INTO naomie_admin.vw_country_partner (partner_code, partner_iso, partner_name, is_aggregate) VALUES (99102, 'ANA', 'Analyst Test', 'N');
PROMPT === A3. AUDITOR (AUD_REVIEWER): can read the audit log, cannot change it
CONNECT aud_reviewer/"&auditor_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
SELECT COUNT(*) AS audit_rows_visible FROM naomie_admin.audit_log;
DELETE FROM naomie_admin.audit_log;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === S1. SQL INJECTION: an unsafe function (string concatenation) is created for the demonstration only
CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
CREATE OR REPLACE FUNCTION fn_search_partner_unsafe (p_name IN VARCHAR2) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM partner WHERE partner_name = ''' || p_name || '''' INTO v_count;
  RETURN v_count;
END fn_search_partner_unsafe;
/
SELECT fn_search_partner_unsafe('Kenya') AS normal_search, fn_search_partner_unsafe('x'' OR ''1''=''1') AS injected_search FROM dual;
PROMPT === S2. The SAFE package: the same injected text finds nothing, and wildcards are not special
DECLARE
  v_cur  SYS_REFCURSOR;
  v_code partner.partner_code%TYPE;
  v_name partner.partner_name%TYPE;
  v_n    NUMBER;
  PROCEDURE prc_count (p_text IN VARCHAR2) IS
  BEGIN
    v_n := 0;
    v_cur := pkg_secure_search.fn_search_partner(p_text);
    LOOP
      FETCH v_cur INTO v_code, v_name;
      EXIT WHEN v_cur%NOTFOUND;
      v_n := v_n + 1;
    END LOOP;
    CLOSE v_cur;
    DBMS_OUTPUT.PUT_LINE('Search text [' || p_text || '] found ' || v_n || ' partner(s)');
  END prc_count;
BEGIN
  prc_count('ken');
  prc_count('x'' OR ''1''=''1');
  prc_count('%');
END;
/
PROMPT === S3. Table name chosen by the user: white list + DBMS_ASSERT
DECLARE
  v_rows NUMBER;
  PROCEDURE prc_try (p_table IN VARCHAR2) IS
  BEGIN
    pkg_secure_search.prc_count_rows(p_table, v_rows);
    DBMS_OUTPUT.PUT_LINE('[' || p_table || '] -> ' || v_rows || ' rows');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('[' || p_table || '] -> REJECTED: ' || SQLERRM);
  END prc_try;
BEGIN
  prc_try('PARTNER');
  prc_try('PARTNER WHERE 1=0');
  prc_try('PARTNER; DROP TABLE PARTNER');
  prc_try('DUAL');
END;
/
SELECT COUNT(*) AS partner_table_still_intact FROM partner;
DROP FUNCTION fn_search_partner_unsafe;
EXEC prc_clear_test_date
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;
