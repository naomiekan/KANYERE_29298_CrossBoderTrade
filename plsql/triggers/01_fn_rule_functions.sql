-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 01 (Phase VI): functions of the weekday / holiday rule. Run as NAOMIE_ADMIN inside the PDB.
-- fn_get_effective_date: today, or the TEST DATE stored in RULE_CLOCK (used to test weekdays, weekends and holidays).
-- fn_is_test_mode: 'Y' when a test date is active.
-- fn_get_holiday_name: name of the holiday on a date (NULL if none).
-- fn_check_restriction: THE function of task 2. Returns HOLIDAY, WEEKDAY or NONE for a date.
-- The weekday test uses TO_CHAR(..., 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') so it does not depend on the language or territory settings.
-- "Upcoming month": a holiday is active when its date is inside the window from the first day of the current month
-- to the last day of the next month. ADD_MONTHS and LAST_DAY make the window roll over correctly at the end of a
-- month and of a year (in December the window includes January of the next year).

CREATE OR REPLACE FUNCTION fn_get_effective_date RETURN DATE
IS
  v_test_date DATE;
BEGIN
  SELECT test_date INTO v_test_date FROM rule_clock WHERE clock_id = 1;
  RETURN TRUNC(NVL(v_test_date, SYSDATE));
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN TRUNC(SYSDATE);
END fn_get_effective_date;
/
SHOW ERRORS

CREATE OR REPLACE FUNCTION fn_is_test_mode RETURN VARCHAR2
IS
  v_test_date DATE;
BEGIN
  SELECT test_date INTO v_test_date FROM rule_clock WHERE clock_id = 1;
  RETURN CASE WHEN v_test_date IS NULL THEN 'N' ELSE 'Y' END;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 'N';
END fn_is_test_mode;
/
SHOW ERRORS

CREATE OR REPLACE FUNCTION fn_get_holiday_name (p_date IN DATE) RETURN holidays.holiday_name%TYPE
IS
  v_name holidays.holiday_name%TYPE;
BEGIN
  SELECT holiday_name INTO v_name FROM holidays WHERE holiday_date = TRUNC(p_date);
  RETURN v_name;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
END fn_get_holiday_name;
/
SHOW ERRORS

CREATE OR REPLACE FUNCTION fn_check_restriction (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2
IS
  v_date  DATE;
  v_day   VARCHAR2(3);
  v_count PLS_INTEGER;
BEGIN
  v_date := TRUNC(NVL(p_date, fn_get_effective_date));
  SELECT COUNT(*) INTO v_count
  FROM   holidays
  WHERE  holiday_date = v_date
  AND    holiday_date BETWEEN TRUNC(v_date, 'MM') AND LAST_DAY(ADD_MONTHS(v_date, 1));
  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;
  v_day := TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
  IF v_day IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
    RETURN 'WEEKDAY';
  END IF;
  RETURN 'NONE';
END fn_check_restriction;
/
SHOW ERRORS
