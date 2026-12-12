-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Test script 13: the weekday / holiday rule (Phase VI). Run in SQL*Plus. It reconnects as several users.
-- The administrator sets a TEST DATE (table RULE_CLOCK) so that weekdays, weekends and holidays can be tested on any day.
-- Test dates: Monday 2026-12-14 (weekday), Saturday 2026-12-19 (weekend), Saturday 2026-12-26 (Boxing Day),
-- Friday 2026-12-25 (Christmas Day, a holiday that is also a weekday).

SET SQLBLANKLINES ON
SET DEFINE ON
SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 60
ACCEPT admin_pwd CHAR PROMPT 'Password of the admin user (lab convention, not stored): ' HIDE
ACCEPT clerk_pwd CHAR PROMPT 'Password of EMP_CLERK: ' HIDE


CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_clear_test_date

PROMPT === T0. fn_check_restriction on chosen dates, including the end of a month and the end of a year
COLUMN check_date FORMAT A12
SELECT TO_CHAR(d, 'YYYY-MM-DD') AS check_date, TO_CHAR(d, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday, fn_check_restriction(d) AS result
FROM  (SELECT DATE '2026-12-14' AS d FROM dual UNION ALL SELECT DATE '2026-12-19' FROM dual
       UNION ALL SELECT DATE '2026-12-25' FROM dual UNION ALL SELECT DATE '2026-12-26' FROM dual
       UNION ALL SELECT DATE '2026-12-31' FROM dual UNION ALL SELECT DATE '2027-01-01' FROM dual
       UNION ALL SELECT DATE '2027-01-02' FROM dual UNION ALL SELECT DATE '2027-01-03' FROM dual)
ORDER BY d;
EXEC prc_set_test_date(DATE '2026-12-14')
PROMPT --- Holidays of the upcoming month window seen from 2026-12-14 (expected: 5 rows, 1 February is outside)
SELECT TO_CHAR(holiday_date, 'YYYY-MM-DD') AS holiday_date, weekday, holiday_name FROM vw_upcoming_holidays ORDER BY holiday_date;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === T1. WEEKDAY (test date Monday 2026-12-14): INSERT, UPDATE and DELETE must be DENIED
CONNECT emp_clerk/"&clerk_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
INSERT INTO naomie_admin.partner (partner_code, partner_iso, partner_name) VALUES (99101, 'EMA', 'Employee Test A');
UPDATE naomie_admin.import_record SET cif_value_usd = cif_value_usd WHERE import_id = (SELECT MIN(import_id) FROM naomie_admin.import_record);
DELETE FROM naomie_admin.import_record WHERE import_id = -1;
INSERT INTO naomie_admin.import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2025, 99101, '87', 10);
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === T2. WEEKEND (test date Saturday 2026-12-19): the same actions are ALLOWED
CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_set_test_date(DATE '2026-12-19')
CONNECT emp_clerk/"&clerk_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
INSERT INTO naomie_admin.partner (partner_code, partner_iso, partner_name) VALUES (99101, 'EMA', 'Employee Test A');
INSERT INTO naomie_admin.import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2025, 99101, '87', 10);
UPDATE naomie_admin.import_record SET cif_value_usd = 20 WHERE partner_code = 99101;
DELETE FROM naomie_admin.import_record WHERE partner_code = 99101;
ROLLBACK;
SELECT COUNT(*) AS test_partner_left FROM naomie_admin.partner WHERE partner_code = 99101;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === T3. HOLIDAY on a weekend (test date Saturday 2026-12-26, Boxing Day): DENIED
CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_set_test_date(DATE '2026-12-26')
CONNECT emp_clerk/"&clerk_pwd"@//localhost:1521/c_29298_naomie_importcost_db
SHOW USER
INSERT INTO naomie_admin.partner (partner_code, partner_iso, partner_name) VALUES (99101, 'EMA', 'Employee Test A');
PROMPT === T3b. HOLIDAY on a weekday (test date Friday 2026-12-25, Christmas Day): DENIED, the holiday is named
CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_set_test_date(DATE '2026-12-25')
CONNECT emp_clerk/"&clerk_pwd"@//localhost:1521/c_29298_naomie_importcost_db
INSERT INTO naomie_admin.import_record (period_year, partner_code, chapter_code, cif_value_usd) VALUES (2025, 99101, '87', 10);
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user FROM dual;

PROMPT === Back to the real date
CONNECT naomie_admin/"&admin_pwd"@//localhost:1521/c_29298_naomie_importcost_db
EXEC prc_clear_test_date
SELECT fn_check_restriction AS status_today, fn_is_test_mode AS test_mode FROM dual;
