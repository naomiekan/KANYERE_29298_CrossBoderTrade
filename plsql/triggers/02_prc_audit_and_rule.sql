-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 02 (Phase VI): audit writer, rule checkers and test-date procedures.
-- prc_write_audit is an AUTONOMOUS TRANSACTION: it commits by itself, so a DENIED attempt stays in the audit log
-- even though the denied statement is cancelled (rolled back) by the exception raised in the trigger.
-- If the audit row cannot be written, the action is cancelled too (the system fails closed).
-- Error numbers: ORA-20901 weekday, ORA-20902 holiday, ORA-20903 audit failure, ORA-20904 missing test date.

CREATE OR REPLACE PROCEDURE prc_write_audit (
  p_table_name IN VARCHAR2,
  p_operation  IN VARCHAR2,
  p_result     IN VARCHAR2,
  p_reason     IN VARCHAR2 DEFAULT NULL,
  p_rows       IN NUMBER   DEFAULT NULL
)
IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (db_user, check_date, test_mode, table_name, operation, result, reason, rows_affected)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), fn_get_effective_date, fn_is_test_mode,
          p_table_name, p_operation, p_result, SUBSTR(p_reason, 1, 200), p_rows);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20903, 'The audit log could not be written, so the action was cancelled: ' || SQLERRM);
END prc_write_audit;
/
SHOW ERRORS

-- Checks the rule. If the action is forbidden: logs DENIED (autonomous) and raises a clear error. Otherwise returns quietly.
CREATE OR REPLACE PROCEDURE prc_check_rule (
  p_table_name IN VARCHAR2,
  p_operation  IN VARCHAR2
)
IS
  v_date        DATE;
  v_restriction VARCHAR2(10);
  v_holiday     holidays.holiday_name%TYPE;
BEGIN
  v_date        := fn_get_effective_date;
  v_restriction := fn_check_restriction(v_date);
  IF v_restriction = 'HOLIDAY' THEN
    v_holiday := fn_get_holiday_name(v_date);
    prc_write_audit(p_table_name, p_operation, 'DENIED', 'Public holiday: ' || v_holiday);
    RAISE_APPLICATION_ERROR(-20902, 'ACCESS DENIED: ' || p_operation || ' on ' || p_table_name
      || ' is not allowed on a public holiday (' || v_holiday || ', ' || TO_CHAR(v_date, 'YYYY-MM-DD')
      || '). This attempt was recorded in the audit log.');
  ELSIF v_restriction = 'WEEKDAY' THEN
    prc_write_audit(p_table_name, p_operation, 'DENIED', 'Weekday (Monday to Friday)');
    RAISE_APPLICATION_ERROR(-20901, 'ACCESS DENIED: ' || p_operation || ' on ' || p_table_name
      || ' is not allowed on weekdays (Monday to Friday). Please try again on Saturday or Sunday.'
      || ' This attempt was recorded in the audit log.');
  END IF;
END prc_check_rule;
/
SHOW ERRORS

-- Used by the simple triggers: checks the rule and, if the action is allowed, logs ALLOWED.
CREATE OR REPLACE PROCEDURE prc_enforce_rule (
  p_table_name IN VARCHAR2,
  p_operation  IN VARCHAR2
)
IS
BEGIN
  prc_check_rule(p_table_name, p_operation);
  prc_write_audit(p_table_name, p_operation, 'ALLOWED', 'Weekend and not a holiday');
END prc_enforce_rule;
/
SHOW ERRORS

CREATE OR REPLACE PROCEDURE prc_set_test_date (p_test_date IN DATE)
IS
BEGIN
  IF p_test_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20904, 'A test date is required. Use prc_clear_test_date to return to the real date.');
  END IF;
  UPDATE rule_clock
  SET    test_date = TRUNC(p_test_date), changed_by = SYS_CONTEXT('USERENV', 'SESSION_USER'), changed_at = SYSDATE
  WHERE  clock_id = 1;
  COMMIT;
  prc_write_audit('RULE_CLOCK', 'UPDATE', 'ALLOWED', 'Test date set to ' || TO_CHAR(p_test_date, 'YYYY-MM-DD'), 1);
END prc_set_test_date;
/
SHOW ERRORS

CREATE OR REPLACE PROCEDURE prc_clear_test_date
IS
BEGIN
  UPDATE rule_clock
  SET    test_date = NULL, changed_by = SYS_CONTEXT('USERENV', 'SESSION_USER'), changed_at = SYSDATE
  WHERE  clock_id = 1;
  COMMIT;
  prc_write_audit('RULE_CLOCK', 'UPDATE', 'ALLOWED', 'Test date cleared: the real date is used again', 1);
END prc_clear_test_date;
/
SHOW ERRORS
