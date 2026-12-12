-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Test script 11: tests of every function, procedure and package subprogram (Phase V).
-- Run as NAOMIE_ADMIN inside the PDB, after the data is loaded and objects 01 to 10 are compiled.
-- Each test writes one row in TEST_LOG with the expected result, the actual result and PASS/FAIL.
-- The test data (partner codes 99001 and above) is always rolled back; the log rows are kept because
-- PRC_LOG_TEST is an autonomous transaction.

SET SQLBLANKLINES ON
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 250
SET PAGESIZE 100

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE test_log PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_test_log';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -2289 THEN RAISE; END IF;
END;
/

CREATE TABLE test_log (
  test_no          NUMBER(5)      CONSTRAINT nn_test_log_no NOT NULL,
  subprogram       VARCHAR2(60)   CONSTRAINT nn_test_log_subprogram NOT NULL,
  test_type        VARCHAR2(10)   CONSTRAINT nn_test_log_type NOT NULL,
  description      VARCHAR2(200)  CONSTRAINT nn_test_log_description NOT NULL,
  expected_result  VARCHAR2(200),
  actual_result    VARCHAR2(200),
  status           VARCHAR2(4)    CONSTRAINT nn_test_log_status NOT NULL,
  tested_at        DATE           DEFAULT SYSDATE CONSTRAINT nn_test_log_tested_at NOT NULL
) TABLESPACE importcost_data;

CREATE SEQUENCE seq_test_log START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE PROCEDURE prc_log_test (
  p_subprogram  IN VARCHAR2,
  p_test_type   IN VARCHAR2,
  p_description IN VARCHAR2,
  p_expected    IN VARCHAR2,
  p_actual      IN VARCHAR2
)
IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO test_log (test_no, subprogram, test_type, description, expected_result, actual_result, status)
  VALUES (seq_test_log.NEXTVAL, p_subprogram, p_test_type, p_description, p_expected, p_actual,
          CASE WHEN p_expected = p_actual OR (p_expected IS NULL AND p_actual IS NULL) THEN 'PASS' ELSE 'FAIL' END);
  COMMIT;
END prc_log_test;
/
SHOW ERRORS

-- ===== fn_is_valid_chapter =====
BEGIN
  prc_log_test('fn_is_valid_chapter', 'NORMAL',  'Existing chapter 87', 'Y', fn_is_valid_chapter('87'));
  prc_log_test('fn_is_valid_chapter', 'EDGE',    'Chapter 01 keeps its leading zero', 'Y', fn_is_valid_chapter('01'));
  prc_log_test('fn_is_valid_chapter', 'EDGE',    'Well formed code that does not exist (99)', 'N', fn_is_valid_chapter('99'));
  prc_log_test('fn_is_valid_chapter', 'INVALID', 'NULL code', 'N', fn_is_valid_chapter(NULL));
  prc_log_test('fn_is_valid_chapter', 'INVALID', 'Letters in the code (A1)', 'N', fn_is_valid_chapter('A1'));
END;
/

-- ===== fn_get_chapter_description =====
DECLARE
  v_expected hs_chapter_description.description%TYPE;
  v_text     hs_chapter_description.description%TYPE;
  v_code     NUMBER;
BEGIN
  SELECT description INTO v_expected FROM hs_chapter_description WHERE classification_code = 'H6' AND chapter_code = '87';
  prc_log_test('fn_get_chapter_description', 'NORMAL', 'Chapter 87 in 2025 (HS version H6)', SUBSTR(v_expected, 1, 200), SUBSTR(fn_get_chapter_description('87', 2025), 1, 200));
  prc_log_test('fn_get_chapter_description', 'EDGE', 'Chapter 15 is worded differently in 2021 (H4) and 2025 (H6)', 'DIFFERENT',
               CASE WHEN fn_get_chapter_description('15', 2021) <> fn_get_chapter_description('15', 2025) THEN 'DIFFERENT' ELSE 'SAME' END);
  BEGIN
    v_text := fn_get_chapter_description('99', 2025);
    prc_log_test('fn_get_chapter_description', 'INVALID', 'Chapter that does not exist (99)', 'ORA-20011', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('fn_get_chapter_description', 'INVALID', 'Chapter that does not exist (99)', 'ORA-20011', 'ORA' || v_code);
  END;
  BEGIN
    v_text := fn_get_chapter_description('87', 1999);
    prc_log_test('fn_get_chapter_description', 'INVALID', 'Year that does not exist (1999)', 'ORA-20011', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('fn_get_chapter_description', 'INVALID', 'Year that does not exist (1999)', 'ORA-20011', 'ORA' || v_code);
  END;
END;
/

-- ===== fn_get_partner_total =====
DECLARE
  v_partner  partner.partner_code%TYPE;
  v_expected NUMBER;
  v_value    NUMBER;
  v_code     NUMBER;
BEGIN
  SELECT partner_code INTO v_partner FROM partner WHERE partner_name = 'Kenya';
  SELECT SUM(cif_value_usd) INTO v_expected FROM import_record WHERE partner_code = v_partner AND period_year = 2024;
  prc_log_test('fn_get_partner_total', 'NORMAL', 'Kenya total in 2024 equals the SUM in the table', TO_CHAR(v_expected), TO_CHAR(fn_get_partner_total(v_partner, 2024)));
  prc_log_test('fn_get_partner_total', 'EDGE', 'Existing partner in a year with no records (2099) gives 0', '0', TO_CHAR(fn_get_partner_total(v_partner, 2099)));
  BEGIN
    v_value := fn_get_partner_total(999999, 2024);
    prc_log_test('fn_get_partner_total', 'INVALID', 'Partner that does not exist (999999)', 'ORA-20012', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('fn_get_partner_total', 'INVALID', 'Partner that does not exist (999999)', 'ORA-20012', 'ORA' || v_code);
  END;
END;
/

-- ===== fn_get_world_share =====
DECLARE
  v_china    partner.partner_code%TYPE;
  v_world    partner.partner_code%TYPE;
  v_expected NUMBER;
  v_value    NUMBER;
  v_code     NUMBER;
BEGIN
  SELECT partner_code INTO v_china FROM partner WHERE partner_name = 'China';
  SELECT MIN(partner_code) INTO v_world FROM partner WHERE is_aggregate = 'Y';
  SELECT ROUND((SELECT SUM(cif_value_usd) FROM import_record WHERE partner_code = v_china AND period_year = 2025)
               / (SELECT SUM(ir.cif_value_usd) FROM import_record ir JOIN partner p ON p.partner_code = ir.partner_code
                  WHERE p.is_aggregate = 'Y' AND ir.period_year = 2025) * 100, 2)
  INTO   v_expected FROM dual;
  prc_log_test('fn_get_world_share', 'NORMAL', 'China share of the 2025 world total', TO_CHAR(v_expected), TO_CHAR(fn_get_world_share(v_china, 2025)));
  prc_log_test('fn_get_world_share', 'EDGE', 'The world total itself is 100 percent of the world total', '100', TO_CHAR(fn_get_world_share(v_world, 2025)));
  BEGIN
    v_value := fn_get_world_share(v_china, 2099);
    prc_log_test('fn_get_world_share', 'INVALID', 'Year without a world total (2099)', 'ORA-20013', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('fn_get_world_share', 'INVALID', 'Year without a world total (2099)', 'ORA-20013', 'ORA' || v_code);
  END;
  BEGIN
    v_value := fn_get_world_share(999999, 2025);
    prc_log_test('fn_get_world_share', 'INVALID', 'Partner that does not exist (999999)', 'ORA-20012', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('fn_get_world_share', 'INVALID', 'Partner that does not exist (999999)', 'ORA-20012', 'ORA' || v_code);
  END;
END;
/

-- ===== prc_add_partner =====
DECLARE
  v_count NUMBER;
  v_flag  partner.is_aggregate%TYPE;
  v_code  NUMBER;
BEGIN
  prc_add_partner(99001, 'ZZA', 'Test Partner A');
  SELECT COUNT(*) INTO v_count FROM partner WHERE partner_code = 99001;
  prc_log_test('prc_add_partner', 'NORMAL', 'A new partner is stored', '1', TO_CHAR(v_count));
  ROLLBACK;

  prc_add_partner(99001, 'ZZA', 'Test Partner A', 'Y');
  SELECT is_aggregate INTO v_flag FROM partner WHERE partner_code = 99001;
  prc_log_test('prc_add_partner', 'EDGE', 'is_aggregate = Y is accepted (boundary of the rule)', 'Y', v_flag);
  ROLLBACK;

  prc_add_partner(99001, 'ZZA', 'Test Partner A');
  BEGIN
    prc_add_partner(99001, 'ZZB', 'Test Partner B');
    prc_log_test('prc_add_partner', 'INVALID', 'Duplicate partner code', 'ORA-20021', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_partner', 'INVALID', 'Duplicate partner code', 'ORA-20021', 'ORA' || v_code);
  END;
  BEGIN
    prc_add_partner(99002, 'ZZC', 'Test Partner C', 'X');
    prc_log_test('prc_add_partner', 'INVALID', 'is_aggregate = X breaks the data rule', 'ORA-20022', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_partner', 'INVALID', 'is_aggregate = X breaks the data rule', 'ORA-20022', 'ORA' || v_code);
  END;
  BEGIN
    prc_add_partner(99003, 'ZZD', NULL);
    prc_log_test('prc_add_partner', 'INVALID', 'NULL partner name', 'ORA-20020', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_partner', 'INVALID', 'NULL partner name', 'ORA-20020', 'ORA' || v_code);
  END;
  ROLLBACK;
END;
/

-- ===== prc_add_import_record =====
DECLARE
  v_id   import_record.import_id%TYPE;
  v_code NUMBER;
BEGIN
  prc_add_partner(99002, 'ZZB', 'Test Partner B');
  prc_add_import_record(2025, 99002, '87', 1000, 0, v_id);
  prc_log_test('prc_add_import_record', 'NORMAL', 'A valid record gets a new import_id (OUT parameter)', 'ID CREATED', CASE WHEN v_id IS NOT NULL THEN 'ID CREATED' ELSE 'NO ID' END);
  prc_add_import_record(2025, 99002, '88', 0, 0, v_id);
  prc_log_test('prc_add_import_record', 'EDGE', 'A value of exactly 0 is accepted (boundary of the rule)', 'ID CREATED', CASE WHEN v_id IS NOT NULL THEN 'ID CREATED' ELSE 'NO ID' END);
  BEGIN
    prc_add_import_record(2025, 99002, '89', -5, 0, v_id);
    prc_log_test('prc_add_import_record', 'INVALID', 'Negative value', 'ORA-20030', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_import_record', 'INVALID', 'Negative value', 'ORA-20030', 'ORA' || v_code);
  END;
  BEGIN
    prc_add_import_record(2025, 99002, '99', 10, 0, v_id);
    prc_log_test('prc_add_import_record', 'INVALID', 'Chapter 99 does not exist', 'ORA-20033', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_import_record', 'INVALID', 'Chapter 99 does not exist', 'ORA-20033', 'ORA' || v_code);
  END;
  BEGIN
    prc_add_import_record(2025, 99002, '87', 10, 0, v_id);
    prc_log_test('prc_add_import_record', 'INVALID', 'Same year, partner and chapter twice', 'ORA-20031', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_import_record', 'INVALID', 'Same year, partner and chapter twice', 'ORA-20031', 'ORA' || v_code);
  END;
  BEGIN
    prc_add_import_record(2099, 99002, '87', 10, 0, v_id);
    prc_log_test('prc_add_import_record', 'INVALID', 'Year 2099 does not exist', 'ORA-20032', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_add_import_record', 'INVALID', 'Year 2099 does not exist', 'ORA-20032', 'ORA' || v_code);
  END;
  ROLLBACK;
END;
/

-- ===== prc_update_import_value =====
DECLARE
  v_id     import_record.import_id%TYPE;
  v_value  import_record.cif_value_usd%TYPE;
  v_stored import_record.cif_value_usd%TYPE;
  v_code   NUMBER;
BEGIN
  prc_add_partner(99003, 'ZZC', 'Test Partner C');
  prc_add_import_record(2025, 99003, '87', 500, 0, v_id);
  v_value := 800;
  prc_update_import_value(v_id, v_value);
  SELECT cif_value_usd INTO v_stored FROM import_record WHERE import_id = v_id;
  prc_log_test('prc_update_import_value', 'NORMAL', 'IN OUT returns the old value (500)', '500', TO_CHAR(v_value));
  prc_log_test('prc_update_import_value', 'NORMAL', 'The new value (800) is stored', '800', TO_CHAR(v_stored));
  v_value := 0;
  prc_update_import_value(v_id, v_value);
  SELECT cif_value_usd INTO v_stored FROM import_record WHERE import_id = v_id;
  prc_log_test('prc_update_import_value', 'EDGE', 'New value 0 is accepted and the old value (800) is returned', '800/0', TO_CHAR(v_value) || '/' || TO_CHAR(v_stored));
  BEGIN
    v_value := -1;
    prc_update_import_value(v_id, v_value);
    prc_log_test('prc_update_import_value', 'INVALID', 'Negative new value', 'ORA-20040', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_update_import_value', 'INVALID', 'Negative new value', 'ORA-20040', 'ORA' || v_code);
  END;
  BEGIN
    v_value := 10;
    prc_update_import_value(-1, v_value);
    prc_log_test('prc_update_import_value', 'INVALID', 'Record that does not exist', 'ORA-20041', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_update_import_value', 'INVALID', 'Record that does not exist', 'ORA-20041', 'ORA' || v_code);
  END;
  ROLLBACK;
END;
/

-- ===== prc_remove_import_record =====
DECLARE
  v_id      import_record.import_id%TYPE;
  v_removed import_record.cif_value_usd%TYPE;
  v_world   import_record.import_id%TYPE;
  v_count   NUMBER;
  v_code    NUMBER;
BEGIN
  prc_add_partner(99004, 'ZZD', 'Test Partner D');
  prc_add_import_record(2025, 99004, '87', 750, 0, v_id);
  prc_remove_import_record(v_id, v_removed);
  SELECT COUNT(*) INTO v_count FROM import_record WHERE import_id = v_id;
  prc_log_test('prc_remove_import_record', 'NORMAL', 'The removed value (750) is returned and the record is gone', '750/0', TO_CHAR(v_removed) || '/' || TO_CHAR(v_count));
  BEGIN
    prc_remove_import_record(-1, v_removed);
    prc_log_test('prc_remove_import_record', 'INVALID', 'Record that does not exist', 'ORA-20051', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_remove_import_record', 'INVALID', 'Record that does not exist', 'ORA-20051', 'ORA' || v_code);
  END;
  SELECT MIN(ir.import_id) INTO v_world FROM import_record ir JOIN partner p ON p.partner_code = ir.partner_code WHERE p.is_aggregate = 'Y';
  BEGIN
    prc_remove_import_record(v_world, v_removed);
    prc_log_test('prc_remove_import_record', 'INVALID', 'Record of the world total is protected', 'ORA-20052', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('prc_remove_import_record', 'INVALID', 'Record of the world total is protected', 'ORA-20052', 'ORA' || v_code);
  END;
  ROLLBACK;
END;
/

-- ===== pkg_import_admin.prc_adjust_partner_year =====
DECLARE
  v_id    import_record.import_id%TYPE;
  v_rows  PLS_INTEGER;
  v_sum   NUMBER;
  v_code  NUMBER;
BEGIN
  prc_add_partner(99005, 'ZZE', 'Test Partner E');
  prc_add_import_record(2025, 99005, '87', 1000, 0, v_id);
  prc_add_import_record(2025, 99005, '88', 2000, 0, v_id);
  SAVEPOINT sp_setup;

  pkg_import_admin.prc_adjust_partner_year(99005, 2025, 10, v_rows);
  SELECT SUM(cif_value_usd) INTO v_sum FROM import_record WHERE partner_code = 99005;
  prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'NORMAL', 'Plus 10 percent: 2 rows changed and the total becomes 3300', '2/3300', TO_CHAR(v_rows) || '/' || TO_CHAR(v_sum));
  ROLLBACK TO sp_setup;

  pkg_import_admin.prc_adjust_partner_year(99005, 2025, -100, v_rows);
  SELECT SUM(cif_value_usd) INTO v_sum FROM import_record WHERE partner_code = 99005;
  prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'EDGE', 'Minus 100 percent (lowest allowed): all values become 0', '2/0', TO_CHAR(v_rows) || '/' || TO_CHAR(v_sum));
  ROLLBACK TO sp_setup;

  pkg_import_admin.prc_adjust_partner_year(99005, 2025, 100, v_rows);
  SELECT SUM(cif_value_usd) INTO v_sum FROM import_record WHERE partner_code = 99005;
  prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'EDGE', 'Plus 100 percent (highest allowed): the total doubles to 6000', '2/6000', TO_CHAR(v_rows) || '/' || TO_CHAR(v_sum));
  ROLLBACK TO sp_setup;

  BEGIN
    pkg_import_admin.prc_adjust_partner_year(99005, 2025, 150, v_rows);
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'Percentage above the limit (150)', 'ORA-20061', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'Percentage above the limit (150)', 'ORA-20061', 'ORA' || v_code);
  END;
  BEGIN
    pkg_import_admin.prc_adjust_partner_year(99005, 2025, NULL, v_rows);
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'NULL percentage', 'ORA-20061', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'NULL percentage', 'ORA-20061', 'ORA' || v_code);
  END;
  BEGIN
    pkg_import_admin.prc_adjust_partner_year(99005, 2099, 10, v_rows);
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'Partner with no records in the year (2099)', 'ORA-20062', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('pkg_import_admin.prc_adjust_partner_year', 'INVALID', 'Partner with no records in the year (2099)', 'ORA-20062', 'ORA' || v_code);
  END;
  ROLLBACK;
END;
/

-- ===== pkg_import_admin.prc_add_partner_with_record (transaction) =====
DECLARE
  v_id     import_record.import_id%TYPE;
  v_part   NUMBER;
  v_rec    NUMBER;
  v_code   NUMBER;
BEGIN
  pkg_import_admin.prc_add_partner_with_record(99006, 'ZZF', 'Test Partner F', 2025, '87', 400, v_id);
  SELECT COUNT(*) INTO v_part FROM partner WHERE partner_code = 99006;
  SELECT COUNT(*) INTO v_rec FROM import_record WHERE partner_code = 99006;
  prc_log_test('pkg_import_admin.prc_add_partner_with_record', 'NORMAL', 'Partner and first record are both stored', '1/1', TO_CHAR(v_part) || '/' || TO_CHAR(v_rec));
  ROLLBACK;

  BEGIN
    pkg_import_admin.prc_add_partner_with_record(99007, 'ZZG', 'Test Partner G', 2025, '99', 400, v_id);
    prc_log_test('pkg_import_admin.prc_add_partner_with_record', 'INVALID', 'Invalid chapter in the second step', 'ORA-20033', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('pkg_import_admin.prc_add_partner_with_record', 'INVALID', 'Invalid chapter in the second step', 'ORA-20033', 'ORA' || v_code);
  END;
  SELECT COUNT(*) INTO v_part FROM partner WHERE partner_code = 99007;
  prc_log_test('pkg_import_admin.prc_add_partner_with_record', 'ROLLBACK', 'The partner of the failed unit was rolled back (0 left)', '0', TO_CHAR(v_part));
  ROLLBACK;
END;
/

-- ===== pkg_import_admin.fn_get_growth_rate =====
DECLARE
  v_china    partner.partner_code%TYPE;
  v_t24      NUMBER;
  v_t25      NUMBER;
  v_value    NUMBER;
  v_code     NUMBER;
BEGIN
  SELECT partner_code INTO v_china FROM partner WHERE partner_name = 'China';
  SELECT SUM(cif_value_usd) INTO v_t24 FROM import_record WHERE partner_code = v_china AND period_year = 2024;
  SELECT SUM(cif_value_usd) INTO v_t25 FROM import_record WHERE partner_code = v_china AND period_year = 2025;
  prc_log_test('pkg_import_admin.fn_get_growth_rate', 'NORMAL', 'China growth from 2024 to 2025 (percent)', TO_CHAR(ROUND((v_t25 - v_t24) / v_t24 * 100, 2)), TO_CHAR(pkg_import_admin.fn_get_growth_rate(v_china, 2025)));
  prc_log_test('pkg_import_admin.fn_get_growth_rate', 'EDGE', 'First year (2021) has no previous year, so the rate is NULL', NULL, TO_CHAR(pkg_import_admin.fn_get_growth_rate(v_china, 2021)));
  BEGIN
    v_value := pkg_import_admin.fn_get_growth_rate(v_china, 2099);
    prc_log_test('pkg_import_admin.fn_get_growth_rate', 'INVALID', 'Year without data (2099)', 'ORA-20064', 'no error');
  EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    prc_log_test('pkg_import_admin.fn_get_growth_rate', 'INVALID', 'Year without data (2099)', 'ORA-20064', 'ORA' || v_code);
  END;
END;
/

-- ===== Transaction proof: a unit that fails part-way leaves the data unchanged =====
DECLARE
  v_id          import_record.import_id%TYPE;
  v_partners_0  NUMBER; v_records_0 NUMBER; v_total_0 NUMBER;
  v_partners_1  NUMBER; v_records_1 NUMBER; v_total_1 NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_partners_0 FROM partner;
  SELECT COUNT(*), NVL(SUM(cif_value_usd), 0) INTO v_records_0, v_total_0 FROM import_record;
  SAVEPOINT sp_unit;
  BEGIN
    prc_add_partner(99008, 'ZZH', 'Test Partner H');
    prc_add_import_record(2025, 99008, '87', 100, 0, v_id);
    prc_add_import_record(2025, 99008, '99', 100, 0, v_id);   -- fails: chapter 99 does not exist
  EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO sp_unit;
  END;
  SELECT COUNT(*) INTO v_partners_1 FROM partner;
  SELECT COUNT(*), NVL(SUM(cif_value_usd), 0) INTO v_records_1, v_total_1 FROM import_record;
  prc_log_test('transaction proof', 'ROLLBACK', 'Partners, records and total value are the same before and after the failed unit',
               v_partners_0 || '/' || v_records_0 || '/' || v_total_0, v_partners_1 || '/' || v_records_1 || '/' || v_total_1);
  ROLLBACK;
END;
/

-- ===== Results =====
COLUMN subprogram FORMAT A46
COLUMN description FORMAT A70
COLUMN expected_result FORMAT A22
COLUMN actual_result FORMAT A22
SELECT test_no, subprogram, test_type, description, expected_result, actual_result, status FROM test_log ORDER BY test_no;
SELECT test_type, status, COUNT(*) AS tests FROM test_log GROUP BY test_type, status ORDER BY test_type, status;
SELECT COUNT(*) AS test_partners_left FROM partner WHERE partner_code >= 99000;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
