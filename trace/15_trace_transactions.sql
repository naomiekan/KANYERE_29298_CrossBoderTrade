-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Trace script 15 (Phase VI): SQL Trace of TWO different transactions, to be formatted with TKPROF.
-- Transaction 1: one bulk correction (explicit cursor, BULK COLLECT and FORALL) inside pkg_import_admin.
-- Transaction 2: the same correction done row by row in a loop.
-- Both change the 2025 imports of China by +5 percent and are ROLLED BACK, so the data stays unchanged.
-- A test date (Saturday) is used so that the weekday rule allows the changes. Run in SQL*Plus.

SET SQLBLANKLINES ON
SET DEFINE ON
SET SERVEROUTPUT ON
SET LINESIZE 250
ACCEPT admin_pwd CHAR PROMPT 'Password of the admin user (lab convention, not stored): ' HIDE


CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_set_test_date(DATE '2026-12-19')

PROMPT === Transaction 1: bulk (FORALL)
ALTER SESSION SET tracefile_identifier = 'T1_BULK';
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE)
DECLARE
  v_china partner.partner_code%TYPE;
  v_rows  PLS_INTEGER;
BEGIN
  SELECT partner_code INTO v_china FROM partner WHERE partner_name = 'China';
  pkg_import_admin.prc_adjust_partner_year(v_china, 2025, 5, v_rows);
  DBMS_OUTPUT.PUT_LINE('Rows updated in bulk: ' || v_rows);
END;
/
ROLLBACK;
EXEC DBMS_SESSION.SESSION_TRACE_DISABLE
COLUMN trace_file FORMAT A110
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
PROMPT === Transaction 2: row by row
ALTER SESSION SET tracefile_identifier = 'T2_ROWS';
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE)
DECLARE
  v_china partner.partner_code%TYPE;
  v_rows  PLS_INTEGER := 0;
BEGIN
  SELECT partner_code INTO v_china FROM partner WHERE partner_name = 'China';
  FOR r IN (SELECT import_id, cif_value_usd FROM import_record WHERE partner_code = v_china AND period_year = 2025) LOOP
    UPDATE import_record SET cif_value_usd = ROUND(r.cif_value_usd * 1.05, 3) WHERE import_id = r.import_id;
    v_rows := v_rows + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Rows updated one by one: ' || v_rows);
END;
/
ROLLBACK;
EXEC DBMS_SESSION.SESSION_TRACE_DISABLE
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

EXEC prc_clear_test_date
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
